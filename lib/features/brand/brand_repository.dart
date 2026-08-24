import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/base_url.dart';
import 'brand_model.dart';

class BrandRepository {
  SharedPreferences? _prefs;
  String? _token;

  int _totalFromApi = 0;
  int get totalFromApi => _totalFromApi;

  Box<BrandEntity> get box => Hive.box<BrandEntity>('brands');

  Future<void> _loadToken() async {
    _prefs ??= await SharedPreferences.getInstance();
    _token = _prefs!.getString('access_token');
  }

  Future<List<BrandEntity>> fetchFromApi(int page, {String? search}) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final params = {
        'page': page.toString(),
        'limit': '15',
        if (search != null && search.isNotEmpty) 'search': search,
      };
      final uri = Uri.parse('$baseUrl/api/brands')
          .replace(queryParameters: params);
      final response = await http.get(uri, headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      });

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final data = decoded['data'] as List;
        _totalFromApi = data.length;

        final fetched = data.asMap().entries.map((e) {
          final item = BrandEntity.fromJson(e.value as Map<String, dynamic>);
          item.orderIndex = e.key;
          return item;
        }).toList();

        final fetchedIds = fetched.map((e) => e.id).toSet();

        if (search == null || search.trim().isEmpty) {
          if (page == 1 && fetched.isEmpty) {
            final keys = box.values
                .where((b) => b.isSynced && b.syncStatus == 'synced')
                .map((b) => b.key)
                .toList();
            await box.deleteAll(keys);
          } else {
            final start = (page - 1) * 15;
            final end = start + 14;
            final keys = box.values
                .where((b) =>
                    b.isSynced &&
                    b.syncStatus == 'synced' &&
                    b.orderIndex != null &&
                    b.orderIndex! >= start &&
                    b.orderIndex! <= end &&
                    !fetchedIds.contains(b.id))
                .map((b) => b.key)
                .toList();
            await box.deleteAll(keys);
          }
        }

        for (final item in fetched) {
          final idx = box.values.toList().indexWhere((b) => b.id == item.id);
          final existing = idx != -1 ? box.getAt(idx) : null;
          if (existing != null && existing.syncStatus == 'deleted') continue;
          if (existing != null) {
            existing.name = item.name;
            existing.description = item.description;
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

  Future<Map<String, dynamic>?> store(BrandEntity brand) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/brands'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(brand.toJson()),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = json.decode(res.body);
        final data = body['data'];
        return data is Map<String, dynamic> ? data : null;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> update(BrandEntity brand) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/api/brands/${brand.id}'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(brand.toJson()),
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> delete(BrandEntity brand) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final res = await http.delete(
        Uri.parse('$baseUrl/api/brands/${brand.id}'),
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
}
