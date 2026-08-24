import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/base_url.dart';
import 'purchase_model.dart';

/// Thrown when the server reachably responds but rejects the request
/// (validation error, bad route, etc.) — as opposed to a connectivity
/// failure, which is represented by a `null` return instead.
class PurchaseApiException implements Exception {
  final String message;
  const PurchaseApiException(this.message);
}

class PurchaseRepository {
  int _totalFromApi = 0;
  int get totalFromApi => _totalFromApi;

  Box<PurchaseHiveEntity> get box => Hive.box<PurchaseHiveEntity>('purchases');

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token') ?? '';
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<PurchaseOrderEntity>> fetchPurchases(
    int page, {
    String? search,
  }) async {
    final baseUrl = await getBaseUrl();
    try {
      final queryParams = {
        'page': page.toString(),
        'limit': '20',
        if (search != null && search.isNotEmpty) 'search': search,
      };
      final uri = Uri.parse('$baseUrl/api/purchases')
          .replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: await _headers());
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final dataWrapper = decoded['data'] as Map<String, dynamic>;
        final data = dataWrapper['data'] as List;
        _totalFromApi = (dataWrapper['total'] as num?)?.toInt() ?? 0;

        final fetched = data.asMap().entries.map((e) {
          final order =
              PurchaseOrderEntity.fromJson(e.value as Map<String, dynamic>);
          return (order: order, index: e.key);
        }).toList();

        final fetchedIds = fetched.map((e) => e.order.id).toSet();

        if (search == null || search.trim().isEmpty) {
          if (page == 1 && fetched.isEmpty) {
            final keys = box.values
                .where((h) => h.isSynced && h.syncStatus == 'synced')
                .map((h) => h.key)
                .toList();
            await box.deleteAll(keys);
          } else {
            final start = (page - 1) * 20;
            final end = start + 19;
            final keys = box.values
                .where((h) =>
                    h.isSynced &&
                    h.syncStatus == 'synced' &&
                    h.orderIndex != null &&
                    h.orderIndex! >= start &&
                    h.orderIndex! <= end &&
                    !fetchedIds.contains(h.id))
                .map((h) => h.key)
                .toList();
            await box.deleteAll(keys);
          }
        }

        for (final e in fetched) {
          final idx =
              box.values.toList().indexWhere((h) => h.id == e.order.id);
          final existing = idx != -1 ? box.getAt(idx) : null;
          if (existing != null &&
              (existing.syncStatus == 'pending_ordered' ||
                  existing.syncStatus == 'pending_cancelled')) {
            continue;
          }
          final orderIndex = (page - 1) * 20 + e.index;
          if (existing != null) {
            existing
              ..copyFromOrderEntity(e.order)
              ..isSynced = true
              ..syncStatus = 'synced'
              ..orderIndex = orderIndex;
            await existing.save();
          } else {
            await box.add(PurchaseHiveEntity.fromOrderEntity(
              e.order,
              isSynced: true,
              syncStatus: 'synced',
              orderIndex: orderIndex,
            ));
          }
        }

        return fetched.map((e) => e.order).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<PurchaseOrderEntity?> fetchSinglePurchase(int id) async {
    final baseUrl = await getBaseUrl();
    try {
      final uri = Uri.parse('$baseUrl/api/purchases/$id');
      final response = await http.get(uri, headers: await _headers());
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final order = PurchaseOrderEntity.fromJson(
            decoded['data'] as Map<String, dynamic>);
        await upsertHive(order);
        return order;
      }
    } catch (_) {}
    return null;
  }

  Future<void> upsertHive(
    PurchaseOrderEntity order, {
    bool isSynced = true,
    String syncStatus = 'synced',
    String? creationAction,
  }) async {
    final idx = box.values.toList().indexWhere((h) => h.id == order.id);
    if (idx != -1) {
      final existing = box.getAt(idx)!;
      existing
        ..copyFromOrderEntity(order)
        ..isSynced = isSynced
        ..syncStatus = syncStatus;
      await existing.save();
    } else {
      await box.add(PurchaseHiveEntity.fromOrderEntity(
        order,
        isSynced: isSynced,
        syncStatus: syncStatus,
        creationAction: creationAction,
      ));
    }
  }

  Future<PurchaseOrderEntity?> createPurchase(
      PurchaseOrderEntity order, String action) async {
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/purchases'),
        headers: await _headers(),
        body: jsonEncode(order.toJson(action)),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = json.decode(response.body);
        final data = decoded['data'];
        if (data != null) {
          final id = data['id'] as int?;
          if (id != null) {
            return await fetchSinglePurchase(id);
          }
        }
      }
    } catch (_) {}
    return null;
  }

  /// Returns the updated order on success, `null` on a connectivity
  /// failure, or throws [PurchaseApiException] when the server responds
  /// but rejects the request (so the caller can show the real reason
  /// instead of a generic "no internet" message).
  Future<PurchaseOrderEntity?> updatePurchase(
      int id, PurchaseOrderEntity order, String action) async {
    final baseUrl = await getBaseUrl();
    http.Response response;
    try {
      response = await http.post(
        Uri.parse('$baseUrl/api/purchases/$id'),
        headers: await _headers(),
        body: jsonEncode(order.toJson(action)),
      );
    } catch (_) {
      return null;
    }
    if (response.statusCode == 200 || response.statusCode == 201) {
      return await fetchSinglePurchase(id);
    }
    throw PurchaseApiException(_parseErrorMessage(response));
  }

  String _parseErrorMessage(http.Response response) {
    try {
      final decoded = json.decode(response.body) as Map<String, dynamic>;
      final errors = decoded['errors'] as Map<String, dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        final firstField = errors.values.first;
        if (firstField is List && firstField.isNotEmpty) {
          return firstField.first.toString();
        }
      }
      if (decoded['message'] is String) return decoded['message'] as String;
    } catch (_) {}
    return 'Update failed (${response.statusCode})';
  }

  Future<bool> markOrdered(int id) async {
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/purchases/$id/mark-ordered'),
        headers: await _headers(),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {}
    return false;
  }

  Future<PurchaseOrderEntity?> receivePurchase(
      int id, List<PurchaseItemEntity> items) async {
    final baseUrl = await getBaseUrl();
    try {
      final body = {
        'items': items
            .map((i) => {
                  'purchase_item_id': i.id,
                  'received_quantity': i.receivedQty,
                })
            .toList(),
      };
      final response = await http.post(
        Uri.parse('$baseUrl/api/purchases/$id/receive'),
        headers: await _headers(),
        body: jsonEncode(body),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return await fetchSinglePurchase(id);
      }
    } catch (_) {}
    return null;
  }

  Future<PurchaseOrderEntity?> recordPayment(
      int id, PurchasePaymentEntity payment) async {
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/purchases/$id/payment'),
        headers: await _headers(),
        body: jsonEncode(payment.toJson(id)),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return await fetchSinglePurchase(id);
      }
    } catch (_) {}
    return null;
  }

  Future<bool> cancelPurchase(int id) async {
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/purchases/$id/cancel'),
        headers: await _headers(),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {}
    return false;
  }
}
