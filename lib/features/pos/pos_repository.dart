import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/base_url.dart';
import '../customer/customer_model.dart';
import 'pos_model.dart';

/// Thrown when a checkout/hold request never reached the server
/// (no connectivity, DNS failure, timeout, etc.) — safe to queue offline.
class PosNetworkException implements Exception {}

/// Thrown when the server received the request but rejected it
/// (validation error, 4xx/5xx) — NOT safe to silently queue as "offline",
/// since retrying the exact same payload will keep failing.
class PosApiException implements Exception {
  final String message;
  PosApiException(this.message);
}

class PosRepository {
  SharedPreferences? _prefs;
  String? _token;

  int _totalFromApi = 0;
  int get totalFromApi => _totalFromApi;

  Box<PosProductEntity> get productBox =>
      Hive.box<PosProductEntity>('pos_products');
  Box<PosSaleEntity> get pendingSaleBox =>
      Hive.box<PosSaleEntity>('pos_pending_sales');
  Box<PosHeldSaleEntity> get heldSaleBox =>
      Hive.box<PosHeldSaleEntity>('pos_held_sales');
  Box<CustomerEntity> get customerBox => Hive.box<CustomerEntity>('customers');

  Future<void> _loadToken() async {
    _prefs ??= await SharedPreferences.getInstance();
    _token = _prefs!.getString('access_token');
  }

  Map<String, String> _headers({bool write = false}) => {
    'Accept': 'application/json',
    if (write) 'Content-Type': 'application/json',
    'Authorization': 'Bearer $_token',
  };

  // ─── Products ─────────────────────────────────────────────────────────

  Future<List<PosProductEntity>> fetchProducts(
    int page, {
    String? search,
  }) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final params = {
        'page': page.toString(),
        'limit': '24',
        if (search != null && search.isNotEmpty) 'search': search,
      };
      final uri = Uri.parse(
        '$baseUrl/api/pos/products',
      ).replace(queryParameters: params);
      final response = await http.get(uri, headers: _headers());

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final outer = decoded['data'];
        final data = (outer is Map ? outer['data'] : outer) as List;
        _totalFromApi = outer is Map
            ? ((outer['total'] as num?)?.toInt() ?? data.length)
            : data.length;

        final fetched = data.asMap().entries.map((e) {
          final item = PosProductEntity.fromJson(
            e.value as Map<String, dynamic>,
          );
          item.orderIndex = (page - 1) * 24 + e.key;
          return item;
        }).toList();

        final fetchedIds = fetched.map((e) => e.id).toSet();

        if (search == null || search.trim().isEmpty) {
          if (page == 1 && fetched.isEmpty) {
            await productBox.clear();
          } else {
            final start = (page - 1) * 24;
            final end = start + 23;
            final keys = productBox.values
                .where(
                  (p) =>
                      p.orderIndex != null &&
                      p.orderIndex! >= start &&
                      p.orderIndex! <= end &&
                      !fetchedIds.contains(p.id),
                )
                .map((p) => p.key)
                .toList();
            await productBox.deleteAll(keys);
          }
        }

        for (final item in fetched) {
          final idx = productBox.values.toList().indexWhere(
            (p) => p.id == item.id,
          );
          if (idx != -1) {
            final existing = productBox.getAt(idx)!;
            existing.name = item.name;
            existing.sku = item.sku;
            existing.barcode = item.barcode;
            existing.categoryId = item.categoryId;
            existing.brandId = item.brandId;
            existing.retailPrice = item.retailPrice;
            existing.wholesalePrice = item.wholesalePrice;
            existing.vipPrice = item.vipPrice;
            existing.taxRate = item.taxRate;
            existing.taxType = item.taxType;
            existing.unit = item.unit;
            existing.image = item.image;
            existing.stock = item.stock;
            existing.outOfStock = item.outOfStock;
            existing.branchStocksJson = item.branchStocksJson;
            existing.orderIndex = item.orderIndex;
            await existing.save();
          } else {
            await productBox.add(item);
          }
        }
        return fetched;
      }
    } catch (_) {}

    final localList = productBox.values.toList();
    List<PosProductEntity> filtered = localList;
    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      filtered = localList
          .where(
            (p) =>
                (p.name?.toLowerCase().contains(q) ?? false) ||
                (p.sku?.toLowerCase().contains(q) ?? false) ||
                (p.barcode?.toLowerCase().contains(q) ?? false),
          )
          .toList();
    }
    final start = (page - 1) * 24;
    final end = start + 24;
    if (start >= filtered.length) return [];
    return filtered.sublist(start, end > filtered.length ? filtered.length : end);
  }

  Future<PosProductEntity?> scanBarcode(String code) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final uri = Uri.parse(
        '$baseUrl/api/pos/barcode-scan',
      ).replace(queryParameters: {'code': code});
      final response = await http.get(uri, headers: _headers());
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final data = decoded['data'];
        if (data is Map<String, dynamic>) {
          final product = PosProductEntity.fromJson(data);
          final idx = productBox.values.toList().indexWhere(
            (p) => p.id == product.id,
          );
          if (idx != -1) {
            final existing = productBox.getAt(idx)!;
            existing.stock = product.stock;
            existing.outOfStock = product.outOfStock;
            existing.retailPrice = product.retailPrice;
            existing.wholesalePrice = product.wholesalePrice;
            existing.vipPrice = product.vipPrice;
            await existing.save();
            return existing;
          }
          await productBox.add(product);
          return product;
        }
      }
    } catch (_) {}

    try {
      return productBox.values.firstWhere((p) => p.barcode == code);
    } catch (_) {
      return null;
    }
  }

  // ─── Customers (POS quick search) ────────────────────────────────────

  Future<List<CustomerEntity>> searchPosCustomers(String query) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final uri = Uri.parse('$baseUrl/api/pos/customers').replace(
        queryParameters: {if (query.isNotEmpty) 'search': query},
      );
      final response = await http.get(uri, headers: _headers());
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final outer = decoded['data'];
        final data = (outer is Map ? (outer['data'] ?? outer) : outer) as List;
        final fetched = data
            .map((e) => CustomerEntity.fromJson(e as Map<String, dynamic>))
            .toList();

        for (final c in fetched) {
          final idx = customerBox.values.toList().indexWhere(
            (x) => x.id == c.id,
          );
          if (idx != -1) {
            final existing = customerBox.getAt(idx)!;
            if (existing.syncStatus == 'deleted') continue;
            existing.name = c.name;
            existing.email = c.email;
            existing.phone = c.phone;
            existing.group = c.group;
            existing.creditLimit = c.creditLimit;
            existing.dueAmount = c.dueAmount;
            existing.loyaltyPoints = c.loyaltyPoints;
            existing.notes = c.notes;
            existing.memberSince = c.memberSince;
            existing.isSynced = true;
            existing.syncStatus = 'synced';
            await existing.save();
          } else {
            await customerBox.add(c);
          }
        }
        return fetched;
      }
    } catch (_) {}

    final q = query.toLowerCase();
    return customerBox.values
        .where(
          (c) =>
              c.syncStatus != 'deleted' &&
              (q.isEmpty ||
                  (c.name?.toLowerCase().contains(q) ?? false) ||
                  (c.phone?.toLowerCase().contains(q) ?? false)),
        )
        .toList();
  }

  // ─── Checkout / hold ──────────────────────────────────────────────────

  /// Throws [PosNetworkException] if the request couldn't reach the server,
  /// or [PosApiException] if the server responded with an error.
  Future<Map<String, dynamic>?> checkout(PosSaleEntity sale) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    http.Response response;
    try {
      response = await http.post(
        Uri.parse('$baseUrl/api/pos/checkout'),
        headers: _headers(write: true),
        body: jsonEncode(sale.toCheckoutJson()),
      );
    } catch (_) {
      throw PosNetworkException();
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = json.decode(response.body)['data'];
      return data is Map<String, dynamic> ? data : null;
    }

    String message = 'Checkout failed (${response.statusCode})';
    try {
      final decoded = json.decode(response.body);
      if (decoded is Map) {
        if (decoded['message'] is String) {
          message = decoded['message'] as String;
        }
        final errors = decoded['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            message = firstError.first.toString();
          }
        }
      }
    } catch (_) {}
    throw PosApiException(message);
  }

  // ─── Held sales ───────────────────────────────────────────────────────

  Future<List<PosHeldSaleEntity>> fetchHeldSales(int page) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final uri = Uri.parse(
        '$baseUrl/api/pos/held-sales',
      ).replace(queryParameters: {'page': page.toString()});
      final response = await http.get(uri, headers: _headers());
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final outer = decoded['data'];
        final data = (outer is Map ? (outer['data'] ?? outer) : outer) as List;

        final fetched = data.asMap().entries.map((e) {
          final item = PosHeldSaleEntity.fromListJson(
            e.value as Map<String, dynamic>,
          );
          item.orderIndex = (page - 1) * 15 + e.key;
          return item;
        }).toList();

        final fetchedIds = fetched.map((e) => e.id).toSet();
        if (page == 1) {
          final keys = heldSaleBox.values
              .where((h) => !fetchedIds.contains(h.id))
              .map((h) => h.key)
              .toList();
          await heldSaleBox.deleteAll(keys);
        }

        final result = <PosHeldSaleEntity>[];
        for (final item in fetched) {
          final idx = heldSaleBox.values.toList().indexWhere(
            (h) => h.id == item.id,
          );
          if (idx != -1) {
            final existing = heldSaleBox.getAt(idx)!;
            existing.referenceNo = item.referenceNo;
            existing.itemCount = item.itemCount;
            existing.grandTotal = item.grandTotal;
            existing.customerId = item.customerId;
            existing.customerName = item.customerName;
            existing.createdAt = item.createdAt;
            existing.orderIndex = item.orderIndex;
            existing.discountType = item.discountType;
            existing.discountAmount = item.discountAmount;
            existing.taxAmount = item.taxAmount;
            existing.loyaltyPointsRedeemed = item.loyaltyPointsRedeemed;
            existing.notes = item.notes;
            existing.shippingAmount = item.shippingAmount;
            await existing.save();
            result.add(existing);
          } else {
            await heldSaleBox.add(item);
            result.add(item);
          }
        }
        return result;
      }
    } catch (_) {}
    return heldSaleBox.values.toList();
  }

  Future<PosHeldSaleEntity?> fetchHeldSaleDetail(int id) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/pos/held-sales/$id'),
        headers: _headers(),
      );
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final data = decoded['data'];
        if (data is Map<String, dynamic>) {
          final detail = PosHeldSaleEntity.fromDetailJson(data);
          final idx = heldSaleBox.values.toList().indexWhere(
            (h) => h.id == detail.id,
          );
          if (idx != -1) {
            final existing = heldSaleBox.getAt(idx)!;
            existing.itemsJson = detail.itemsJson;
            existing.discountType = detail.discountType;
            existing.discountAmount = detail.discountAmount;
            existing.taxAmount = detail.taxAmount;
            existing.loyaltyPointsRedeemed = detail.loyaltyPointsRedeemed;
            existing.notes = detail.notes;
            existing.shippingAmount = detail.shippingAmount;
            await existing.save();
          }
          return detail;
        }
      }
    } catch (_) {}
    try {
      return heldSaleBox.values.firstWhere((h) => h.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<bool> deleteHeldSale(int id) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/pos/held-sales/$id'),
        headers: _headers(),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }
}
