import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/base_url.dart';
import 'damage_wastage_model.dart';

class DamageWastageRepository {
  SharedPreferences? _prefs;
  String? _token;

  int _totalFromApi = 0;
  int get totalFromApi => _totalFromApi;

  Box<DamageWastageEntity> get box =>
      Hive.box<DamageWastageEntity>('damage_wastages');

  Future<void> _loadToken() async {
    _prefs ??= await SharedPreferences.getInstance();
    _token = _prefs!.getString('access_token');
  }

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    'Authorization': 'Bearer $_token',
  };

  Map<String, String> get _jsonHeaders => {
    ..._headers,
    'Content-Type': 'application/json',
  };

  Future<List<DamageWastageEntity>> fetchFromApi({int page = 1}) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final uri = Uri.parse('$baseUrl/api/damages').replace(
        queryParameters: {'per_page': '20', 'page': page.toString()},
      );
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final dataWrapper = decoded['data'];
        final list = (dataWrapper is Map ? dataWrapper['data'] : dataWrapper) as List;
        _totalFromApi = (dataWrapper is Map
            ? (dataWrapper['total'] as num?)?.toInt()
            : null) ?? list.length;

        final fetched = list.asMap().entries.map((e) {
          final item = DamageWastageEntity.fromJson(e.value as Map<String, dynamic>);
          item.orderIndex = ((page - 1) * 20) + e.key;
          return item;
        }).toList();

        final fetchedIds = fetched.map((e) => e.id).toSet();

        if (page == 1) {
          final keys = box.values
              .where((e) => !fetchedIds.contains(e.id))
              .map((e) => e.key)
              .toList();
          await box.deleteAll(keys);
        }

        for (final item in fetched) {
          final idx = box.values.toList().indexWhere((e) => e.id == item.id);
          final existing = idx != -1 ? box.getAt(idx) : null;
          if (existing != null) {
            existing.referenceNo = item.referenceNo;
            existing.damageDate = item.damageDate;
            existing.reason = item.reason;
            existing.status = item.status;
            existing.notes = item.notes;
            existing.totalAmount = item.totalAmount;
            existing.createdBy = item.createdBy;
            existing.approvedBy = item.approvedBy;
            existing.approvedAt = item.approvedAt;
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
        Uri.parse('$baseUrl/api/damages/$id'),
        headers: _headers,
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
        Uri.parse('$baseUrl/api/damages'),
        headers: _jsonHeaders,
        body: jsonEncode(payload),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {}
    return false;
  }

  Future<bool> submit(int id) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/damages/$id/submit'),
        headers: _jsonHeaders,
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {}
    return false;
  }

  Future<bool> approve(int id) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/damages/$id/approve'),
        headers: _jsonHeaders,
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {}
    return false;
  }

  Future<bool> reject(int id, {required String reason}) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/damages/$id/reject'),
        headers: _jsonHeaders,
        body: jsonEncode({'reason': reason}),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {}
    return false;
  }

  Future<bool> delete(int id) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/damages/$id'),
        headers: _headers,
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (_) {}
    return false;
  }
}
