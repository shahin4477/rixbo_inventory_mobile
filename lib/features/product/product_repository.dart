import 'dart:convert';
import 'dart:io';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/base_url.dart';
import 'product_model.dart';

class ProductRepository {
  SharedPreferences? _prefs;
  String? _token;

  int _totalFromApi = 0;
  int get totalFromApi => _totalFromApi;

  Box<ProductEntity> get box => Hive.box<ProductEntity>('products');

  Future<void> _loadToken() async {
    _prefs ??= await SharedPreferences.getInstance();
    _token = _prefs!.getString('access_token');
  }

  Future<List<ProductEntity>> fetchFromApi(int page, {String? search}) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final params = {
        'page': page.toString(),
        'limit': '15',
        if (search != null && search.isNotEmpty) 'search': search,
      };
      final uri = Uri.parse('$baseUrl/api/products')
          .replace(queryParameters: params);
      final response = await http.get(uri, headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      });

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final outer = decoded['data'];
        final data = (outer is Map ? outer['data'] : outer) as List;
        _totalFromApi = data.length;

        final fetched = data.asMap().entries.map((e) {
          final item =
              ProductEntity.fromJson(e.value as Map<String, dynamic>);
          item.orderIndex = (page - 1) * 15 + e.key;
          return item;
        }).toList();

        final fetchedIds = fetched.map((e) => e.id).toSet();

        if (search == null || search.trim().isEmpty) {
          if (page == 1 && fetched.isEmpty) {
            final keys = box.values
                .where((p) => p.isSynced && p.syncStatus == 'synced')
                .map((p) => p.key)
                .toList();
            await box.deleteAll(keys);
          } else {
            final start = (page - 1) * 15;
            final end = start + 14;
            final keys = box.values
                .where((p) =>
                    p.isSynced &&
                    p.syncStatus == 'synced' &&
                    p.orderIndex != null &&
                    p.orderIndex! >= start &&
                    p.orderIndex! <= end &&
                    !fetchedIds.contains(p.id))
                .map((p) => p.key)
                .toList();
            await box.deleteAll(keys);
          }
        }

        for (final item in fetched) {
          final idx =
              box.values.toList().indexWhere((p) => p.id == item.id);
          final existing = idx != -1 ? box.getAt(idx) : null;
          if (existing != null && existing.syncStatus == 'deleted') continue;
          if (existing != null) {
            existing.name = item.name;
            existing.sku = item.sku;
            existing.barcode = item.barcode;
            existing.description = item.description;
            existing.categoryId = item.categoryId;
            existing.categoryName = item.categoryName;
            existing.brandId = item.brandId;
            existing.brandName = item.brandName;
            existing.unitId = item.unitId;
            existing.unitName = item.unitName;
            existing.unitShortName = item.unitShortName;
            existing.retailPrice = item.retailPrice;
            existing.wholesalePrice = item.wholesalePrice;
            existing.vipPrice = item.vipPrice;
            existing.costPrice = item.costPrice;
            existing.taxRate = item.taxRate;
            existing.taxType = item.taxType;
            existing.currentStock = item.currentStock;
            existing.minStockLevel = item.minStockLevel;
            existing.openingStock = item.openingStock;
            existing.openingValue = item.openingValue;
            existing.status = item.status;
            existing.image = item.image;
            existing.orderIndex = item.orderIndex;
            existing.isSynced = true;
            existing.syncStatus = 'synced';
            await existing.save();
          } else {
            await box.add(item);
          }
        }
        return fetched;
      }
    } catch (_) {}
    return [];
  }

  Future<Map<String, dynamic>?> store(ProductEntity product) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/products'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(product.toJson()),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = json.decode(res.body);
        final data = body['data'];
        return data is Map<String, dynamic> ? data : null;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> update(ProductEntity product) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/api/products/${product.id}'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(product.toJson()),
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> delete(ProductEntity product) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final res = await http.delete(
        Uri.parse('$baseUrl/api/products/${product.id}'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );
      return res.statusCode == 200 || res.statusCode == 204;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> storeWithImage(
      ProductEntity product, File imageFile) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/api/products'),
      );
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      });
      product.toJson().forEach((key, value) {
        request.fields[key] = value.toString();
      });
      request.files
          .add(await http.MultipartFile.fromPath('image', imageFile.path));
      final streamed = await request.send();
      final body = await streamed.stream.bytesToString();
      if (streamed.statusCode == 200 || streamed.statusCode == 201) {
        final decoded = json.decode(body);
        final data = decoded['data'];
        return data is Map<String, dynamic> ? data : null;
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> updateWithImage(
      ProductEntity product, File imageFile) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/api/products/${product.id}'),
      );
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      });
      request.fields['_method'] = 'PUT';
      product.toJson().forEach((key, value) {
        request.fields[key] = value.toString();
      });
      request.files
          .add(await http.MultipartFile.fromPath('image', imageFile.path));
      final streamed = await request.send();
      final body = await streamed.stream.bytesToString();
      if (streamed.statusCode == 200) {
        final decoded = json.decode(body);
        final data = decoded['data'];
        return data is Map<String, dynamic> ? data : null;
      }
    } catch (_) {}
    return null;
  }
}
