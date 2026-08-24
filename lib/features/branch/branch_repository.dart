import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/base_url.dart';
import 'branch_model.dart';

class BranchRepository {
  SharedPreferences? _prefs;
  String? _token;

  int _totalFromApi = 0;
  int get totalFromApi => _totalFromApi;

  Box<BranchEntity> get box => Hive.box<BranchEntity>('branches');

  Future<void> _loadToken() async {
    _prefs ??= await SharedPreferences.getInstance();
    _token = _prefs!.getString('access_token');
  }

  Future<List<BranchEntity>> fetchFromApi({String? search}) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final params = <String, String>{
        if (search != null && search.isNotEmpty) 'search': search,
      };
      final uri = Uri.parse('$baseUrl/api/branches')
          .replace(queryParameters: params.isEmpty ? null : params);
      final response = await http.get(uri, headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      });

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final data = decoded['data'];
        final list = (data['branches'] as List?) ?? [];
        _totalFromApi = list.length;

        final fetched = list.asMap().entries.map((e) {
          final item =
              BranchEntity.fromJson(e.value as Map<String, dynamic>);
          item.orderIndex = e.key;
          return item;
        }).toList();

        final fetchedIds = fetched.map((e) => e.id).toSet();

        if (search == null || search.trim().isEmpty) {
          final keys = box.values
              .where((b) =>
                  b.isSynced &&
                  b.syncStatus == 'synced' &&
                  !fetchedIds.contains(b.id))
              .map((b) => b.key)
              .toList();
          await box.deleteAll(keys);
        }

        for (final item in fetched) {
          final idx =
              box.values.toList().indexWhere((b) => b.id == item.id);
          final existing = idx != -1 ? box.getAt(idx) : null;
          if (existing != null && existing.syncStatus == 'deleted') continue;
          if (existing != null) {
            existing.name = item.name;
            existing.code = item.code;
            existing.phone = item.phone;
            existing.email = item.email;
            existing.address = item.address;
            existing.city = item.city;
            existing.area = item.area;
            existing.isWarehouse = item.isWarehouse;
            existing.status = item.status;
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

  Future<Map<String, dynamic>?> store(BranchEntity branch) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/branches'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(branch.toJson()),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = json.decode(res.body);
        final data = body['data'];
        return data is Map<String, dynamic> ? data : null;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> update(BranchEntity branch) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/api/branches/${branch.id}'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode(branch.toJson()),
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> delete(BranchEntity branch) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final res = await http.delete(
        Uri.parse('$baseUrl/api/branches/${branch.id}'),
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
