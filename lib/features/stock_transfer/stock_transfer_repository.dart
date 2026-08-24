import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/base_url.dart';
import 'stock_transfer_model.dart';

class StockTransferRepository {
  SharedPreferences? _prefs;
  String? _token;

  int _totalFromApi = 0;
  int get totalFromApi => _totalFromApi;

  Box<StockTransferEntity> get box =>
      Hive.box<StockTransferEntity>('stock_transfers');

  Future<void> _loadToken() async {
    _prefs ??= await SharedPreferences.getInstance();
    _token = _prefs!.getString('access_token');
  }

  Future<List<StockTransferEntity>> fetchFromApi({int page = 1}) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final uri = Uri.parse('$baseUrl/api/transfers').replace(
        queryParameters: {
          'per_page': '20',
          'page': page.toString(),
        },
      );
      final response = await http.get(uri, headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      });

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final dataWrapper = decoded['data'] as Map<String, dynamic>;
        final list = dataWrapper['data'] as List;
        _totalFromApi = (dataWrapper['total'] as num?)?.toInt() ?? 0;

        final fetched = list.asMap().entries.map((e) {
          final item =
              StockTransferEntity.fromJson(e.value as Map<String, dynamic>);
          item.orderIndex = ((page - 1) * 20) + e.key;
          return item;
        }).toList();

        final fetchedIds = fetched.map((e) => e.id).toSet();

        if (page == 1) {
          final keys = box.values
              .where((t) => !fetchedIds.contains(t.id))
              .map((t) => t.key)
              .toList();
          await box.deleteAll(keys);
        }

        for (final item in fetched) {
          final idx =
              box.values.toList().indexWhere((t) => t.id == item.id);
          final existing = idx != -1 ? box.getAt(idx) : null;
          if (existing != null) {
            existing.referenceNo = item.referenceNo;
            existing.fromBranchId = item.fromBranchId;
            existing.fromBranchName = item.fromBranchName;
            existing.toBranchId = item.toBranchId;
            existing.toBranchName = item.toBranchName;
            existing.transferDate = item.transferDate;
            existing.status = item.status;
            existing.notes = item.notes;
            existing.createdAt = item.createdAt;
            existing.orderIndex = item.orderIndex;
            await existing.save();
          } else {
            await box.add(item);
          }
        }
        return fetched;
      }
    } catch (_) {}
    return box.values.toList();
  }

  Future<Map<String, dynamic>?> fetchDetail(int id) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/transfers/$id'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        return decoded['data'] as Map<String, dynamic>?;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> create(Map<String, dynamic> payload) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/transfers'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(payload),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {}
    return false;
  }

  Future<bool> update(int id, Map<String, dynamic> payload) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/transfers/$id'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(payload),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {}
    return false;
  }

  Future<bool> receiveTransfer(
    int id,
    List<Map<String, dynamic>> items, {
    String? notes,
  }) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/transfers/$id/receive'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({'items': items, 'notes': notes}),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {}
    return false;
  }

  Future<bool> cancelTransfer(int id) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/transfers/$id/cancel'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {}
    return false;
  }
}
