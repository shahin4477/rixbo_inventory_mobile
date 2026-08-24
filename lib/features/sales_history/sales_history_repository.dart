import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/base_url.dart';
import 'sale_model.dart';

class SalesHistoryRepository {
  int _totalFromApi = 0;
  int get totalFromApi => _totalFromApi;

  Box<SaleHiveEntity> get box => Hive.box<SaleHiveEntity>('sales_history');

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token') ?? '';
    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<SaleEntity>> fetchSales(int page, {String? search}) async {
    final baseUrl = await getBaseUrl();
    try {
      final queryParams = {
        'page': page.toString(),
        'per_page': '20',
        if (search != null && search.isNotEmpty) 'search': search,
      };
      final uri = Uri.parse('$baseUrl/api/sales')
          .replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: await _headers());
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final dataWrapper = decoded['data'] as Map<String, dynamic>;
        final data = dataWrapper['data'] as List;
        _totalFromApi = (dataWrapper['total'] as num?)?.toInt() ?? 0;

        final fetched = data.asMap().entries.map((e) {
          final sale = SaleEntity.fromJson(e.value as Map<String, dynamic>);
          return (sale: sale, index: e.key);
        }).toList();

        final fetchedIds = fetched.map((e) => e.sale.id).toSet();

        if (search == null || search.trim().isEmpty) {
          if (page == 1 && fetched.isEmpty) {
            await box.clear();
          } else {
            final start = (page - 1) * 20;
            final end = start + 19;
            final keys = box.values
                .where((h) =>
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
          final idx = box.values.toList().indexWhere((h) => h.id == e.sale.id);
          final orderIndex = (page - 1) * 20 + e.index;
          if (idx != -1) {
            final existing = box.getAt(idx)!;
            existing.copyFromSaleEntity(e.sale, orderIndex: orderIndex);
            await existing.save();
          } else {
            await box.add(
              SaleHiveEntity.fromSaleEntity(e.sale, orderIndex: orderIndex),
            );
          }
        }

        return fetched.map((e) => e.sale).toList();
      }
    } catch (_) {
      final local = box.values.toList();
      List<SaleHiveEntity> filtered = local;
      if (search != null && search.isNotEmpty) {
        final q = search.toLowerCase();
        filtered = local
            .where((h) =>
                (h.referenceNo?.toLowerCase().contains(q) ?? false) ||
                (h.customerName?.toLowerCase().contains(q) ?? false))
            .toList();
      }
      filtered.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      final start = (page - 1) * 20;
      if (start >= filtered.length) return [];
      final end = (start + 20).clamp(0, filtered.length);
      return filtered.sublist(start, end).map((h) => h.toSaleEntity()).toList();
    }
    return [];
  }

  Future<SaleEntity?> fetchSingleSale(int id) async {
    final baseUrl = await getBaseUrl();
    try {
      final uri = Uri.parse('$baseUrl/api/sales/$id');
      final response = await http.get(uri, headers: await _headers());
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final sale =
            SaleEntity.fromJson(decoded['data'] as Map<String, dynamic>);
        final idx = box.values.toList().indexWhere((h) => h.id == sale.id);
        if (idx != -1) {
          final existing = box.getAt(idx)!;
          existing.copyFromSaleEntity(sale);
          await existing.save();
        } else {
          await box.add(SaleHiveEntity.fromSaleEntity(sale));
        }
        return sale;
      }
    } catch (_) {
      final idx = box.values.toList().indexWhere((h) => h.id == id);
      if (idx != -1) return box.getAt(idx)!.toSaleEntity();
    }
    return null;
  }
}
