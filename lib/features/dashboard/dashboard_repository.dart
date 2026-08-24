import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/base_url.dart';
import 'dashboard_model.dart';

class DashboardRepository {
  static const _cacheKey = 'snapshot';

  Box<DashboardCacheEntity> get _box =>
      Hive.box<DashboardCacheEntity>('dashboard');

  DateTime? get lastCachedAt {
    final cached = _box.get(_cacheKey);
    if (cached == null) return null;
    return DateTime.tryParse(cached.cachedAt);
  }

  Future<({DashboardData? data, bool fromCache})> fetchDashboard() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("access_token");
    final baseUrl = await getBaseUrl();

    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/dashboard"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final data = decoded['data'] as Map<String, dynamic>;

        await _box.put(
          _cacheKey,
          DashboardCacheEntity(
            rawJson: jsonEncode(data),
            cachedAt: DateTime.now().toIso8601String(),
          ),
        );

        return (data: DashboardData.fromJson(data), fromCache: false);
      }
    } catch (e) {
      // fall through to cached snapshot below
    }

    return (data: _readCache(), fromCache: true);
  }

  DashboardData? _readCache() {
    final cached = _box.get(_cacheKey);
    if (cached == null) return null;
    return DashboardData.fromJson(
      json.decode(cached.rawJson) as Map<String, dynamic>,
    );
  }
}
