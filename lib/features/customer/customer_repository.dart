import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/base_url.dart';
import 'customer_model.dart';

class CustomerRepository {
  SharedPreferences? sharedPreferences;
  String? token;

  int _totalFromApi = 0;
  int get totalFromApi => _totalFromApi;

  Box<CustomerEntity> get customerBox => Hive.box<CustomerEntity>('customers');

  Future<List<CustomerEntity>> fetchCustomersFromApi(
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

      final uri = Uri.parse("$baseUrl/api/customers")
          .replace(queryParameters: queryParams);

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

        List<CustomerEntity> fetched = data.asMap().entries.map((entry) {
          final item = CustomerEntity.fromJson(entry.value);
          item.orderIndex = ((page - 1) * 15) + entry.key;
          return item;
        }).toList();

        final fetchedIds = fetched.map((e) => e.id).toList();

        if (search == null || search.trim().isEmpty) {
          if (page == 1 && fetched.isEmpty) {
            final keysToRemove = customerBox.values
                .where((c) => c.isSynced == true && c.syncStatus == "synced")
                .map((c) => c.key)
                .toList();
            await customerBox.deleteAll(keysToRemove);
          } else {
            final startIndex = (page - 1) * 15;
            final endIndex = startIndex + 14;

            final keysToRemove = customerBox.values
                .where(
                  (c) =>
                      c.isSynced == true &&
                      c.syncStatus == "synced" &&
                      c.orderIndex != null &&
                      c.orderIndex! >= startIndex &&
                      c.orderIndex! <= endIndex &&
                      !fetchedIds.contains(c.id),
                )
                .map((c) => c.key)
                .toList();
            await customerBox.deleteAll(keysToRemove);
          }
        }

        for (var newItem in fetched) {
          final existingIndex = customerBox.values
              .toList()
              .indexWhere((c) => c.id == newItem.id);

          final existing =
              existingIndex != -1 ? customerBox.getAt(existingIndex) : null;

          if (existing != null && existing.syncStatus == "deleted") continue;

          if (existing != null) {
            existing.name = newItem.name;
            existing.email = newItem.email;
            existing.phone = newItem.phone;
            existing.group = newItem.group;
            existing.creditLimit = newItem.creditLimit;
            existing.dueAmount = newItem.dueAmount;
            existing.loyaltyPoints = newItem.loyaltyPoints;
            existing.notes = newItem.notes;
            existing.memberSince = newItem.memberSince;
            existing.orderIndex = newItem.orderIndex;
            existing.isSynced = true;
            existing.syncStatus = "synced";
            await existing.save();
          } else {
            await customerBox.add(newItem);
          }
        }
        return fetched;
      }
    } catch (e) {
      final localList = customerBox.values.toList();
      List<CustomerEntity> filtered = localList;

      if (search != null && search.isNotEmpty) {
        filtered = localList.where((c) {
          final q = search.toLowerCase();
          return (c.name?.toLowerCase().contains(q) == true) ||
              (c.phone?.toLowerCase().contains(q) == true) ||
              (c.email?.toLowerCase().contains(q) == true);
        }).toList();
      }

      final start = (page - 1) * 15;
      final end = start + 15;
      if (start >= filtered.length) return [];
      return filtered.sublist(
          start, end > filtered.length ? filtered.length : end);
    }
    return [];
  }

  Future<Map<String, dynamic>?> storeCustomer(CustomerEntity customer) async {
    sharedPreferences = await SharedPreferences.getInstance();
    token = sharedPreferences!.getString("access_token");
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/customers"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(customer.toJson()),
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

  Future<bool> updateCustomer(CustomerEntity customer) async {
    sharedPreferences = await SharedPreferences.getInstance();
    token = sharedPreferences!.getString("access_token");
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/api/customers/${customer.id}"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(customer.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteCustomer(CustomerEntity customer) async {
    sharedPreferences = await SharedPreferences.getInstance();
    token = sharedPreferences!.getString("access_token");
    final baseUrl = await getBaseUrl();
    try {
      final response = await http.delete(
        Uri.parse("$baseUrl/api/customers/${customer.id}"),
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
