import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/base_url.dart';
import 'category_model.dart';

class CategoryRepository {
  SharedPreferences? _prefs;
  String? _token;

  int _totalFromApi = 0;
  int get totalFromApi => _totalFromApi;

  Box<CategoryEntity> get box => Hive.box<CategoryEntity>('categories');

  Future<void> _loadToken() async {
    _prefs ??= await SharedPreferences.getInstance();
    _token = _prefs!.getString('access_token');
  }

  Future<List<CategoryEntity>> fetchFromApi(int page, {String? search}) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final params = {
        'page': page.toString(),
        'limit': '15',
        if (search != null && search.isNotEmpty) 'search': search,
      };
      final uri = Uri.parse('$baseUrl/api/categories')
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
          final item = CategoryEntity.fromJson(e.value as Map<String, dynamic>);
          item.orderIndex = e.key;
          return item;
        }).toList();

        final fetchedIds = fetched.map((e) => e.id).toSet();

        if (search == null || search.trim().isEmpty) {
          if (page == 1 && fetched.isEmpty) {
            final keys = box.values
                .where((c) => c.isSynced && c.syncStatus == 'synced')
                .map((c) => c.key)
                .toList();
            await box.deleteAll(keys);
          } else {
            final start = (page - 1) * 15;
            final end = start + 14;
            final keys = box.values
                .where((c) =>
                    c.isSynced &&
                    c.syncStatus == 'synced' &&
                    c.orderIndex != null &&
                    c.orderIndex! >= start &&
                    c.orderIndex! <= end &&
                    !fetchedIds.contains(c.id))
                .map((c) => c.key)
                .toList();
            await box.deleteAll(keys);
          }
        }

        for (final item in fetched) {
          final idx =
              box.values.toList().indexWhere((c) => c.id == item.id);
          final existing = idx != -1 ? box.getAt(idx) : null;
          if (existing != null && existing.syncStatus == 'deleted') continue;
          if (existing != null) {
            existing.name = item.name;
            existing.parentId = item.parentId;
            existing.parentName = item.parentName;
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

  Future<Map<String, dynamic>?> store(CategoryEntity cat) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/categories'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(cat.toJson()),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = json.decode(res.body);
        final data = body['data'];
        return data is Map<String, dynamic> ? data : null;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> update(CategoryEntity cat) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/api/categories/${cat.id}'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(cat.toJson()),
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> delete(CategoryEntity cat) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final res = await http.delete(
        Uri.parse('$baseUrl/api/categories/${cat.id}'),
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
