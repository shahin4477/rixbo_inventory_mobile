import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/base_url.dart';
import 'supplier_model.dart';

class SupplierRepository {
  SharedPreferences? sharedPreferences;
  String? token;

  int _totalFromApi = 0;
  int get totalFromApi => _totalFromApi;

  Box<SupplierEntity> get supplierBox => Hive.box<SupplierEntity>('supplier');

  Future<List<SupplierEntity>> fetchSupplierFromApi(
    int page, {
    String? search,
  }) async {
    sharedPreferences = await SharedPreferences.getInstance();
    token = sharedPreferences!.getString("access_token");
    final baseUrl = await getBaseUrl();
    try {
      final queryParams = {
        "page": page.toString(),
        "limit": "15",
        if (search != null && search.isNotEmpty) "search": search,
      };

      final uri = Uri.parse(
        "$baseUrl/api/suppliers",
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final dataWrapper = decoded['data'] as Map<String, dynamic>;
        final data = dataWrapper['data'] as List;
        _totalFromApi = (dataWrapper['total'] as num?)?.toInt() ?? 0;

        List<SupplierEntity> fetchedSupplier = data.asMap().entries.map((
          entry,
        ) {
          final index = entry.key;
          final jsonItem = entry.value;
          final item = SupplierEntity.fromJson(jsonItem);
          item.orderIndex = ((page - 1) * 15) + index;
          return item;
        }).toList();

        final fetchedIds = fetchedSupplier.map((e) => e.id).toList();

        if (search == null || search.trim().isEmpty) {
          if (page == 1 && fetchedSupplier.isEmpty) {
            final keysToRemove = supplierBox.values
                .where((b) => b.isSynced == true && b.syncStatus == "synced")
                .map((b) => b.key)
                .toList();
            await supplierBox.deleteAll(keysToRemove);
          } else {
            final startIndex = (page - 1) * 15;
            final endIndex = startIndex + 14;

            final keysToRemove = supplierBox.values
                .where(
                  (b) =>
                      b.isSynced == true &&
                      b.syncStatus == "synced" &&
                      b.orderIndex != null &&
                      b.orderIndex! >= startIndex &&
                      b.orderIndex! <= endIndex &&
                      !fetchedIds.contains(b.id),
                )
                .map((b) => b.key)
                .toList();

            await supplierBox.deleteAll(keysToRemove);
          }
        }

        for (var newItem in fetchedSupplier) {
          final existingIndex = supplierBox.values.toList().indexWhere(
            (b) => b.id == newItem.id,
          );

          final existing = existingIndex != -1
              ? supplierBox.getAt(existingIndex)
              : null;

          if (existing != null && existing.syncStatus == "deleted") continue;

          if (existing != null) {
            existing.name = newItem.name;
            existing.companyName = newItem.companyName;
            existing.email = newItem.email;
            existing.phone = newItem.phone;
            existing.address = newItem.address;
            existing.status = newItem.status;
            existing.openingBalance = newItem.openingBalance;
            existing.currentBalance = newItem.currentBalance;
            existing.paymentTerms = newItem.paymentTerms;
            existing.notes = newItem.notes;
            existing.orderIndex = newItem.orderIndex;
            existing.isSynced = true;
            existing.syncStatus = "synced";
            await existing.save();
          } else {
            await supplierBox.add(newItem);
          }
        }
        return fetchedSupplier;
      }
    } catch (e) {
      final localList = supplierBox.values.toList();

      List<SupplierEntity> filteredList = localList;

      if (search != null && search.isNotEmpty) {
        filteredList = localList.where((b) {
          return b.name?.toLowerCase().contains(search.toLowerCase()) == true;
        }).toList();
      }

      final start = (page - 1) * 15;
      final end = start + 15;

      if (start >= filteredList.length) return [];

      return filteredList.sublist(
        start,
        end > filteredList.length ? filteredList.length : end,
      );
    }

    return [];
  }

  Future<Map<String, dynamic>?> storeSupplier(SupplierEntity supplier) async {
    sharedPreferences = await SharedPreferences.getInstance();
    token = sharedPreferences!.getString("access_token");
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/suppliers"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(supplier.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['data'];
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  Future<bool> updateSupplier(SupplierEntity supplier) async {
    sharedPreferences = await SharedPreferences.getInstance();
    token = sharedPreferences!.getString("access_token");
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/api/suppliers/${supplier.id}"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(supplier.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteSupplier(SupplierEntity supplier) async {
    sharedPreferences = await SharedPreferences.getInstance();
    token = sharedPreferences!.getString("access_token");
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.delete(
        Uri.parse("$baseUrl/api/suppliers/${supplier.id}"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }
}
