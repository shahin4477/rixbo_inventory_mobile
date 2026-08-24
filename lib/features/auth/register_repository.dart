import 'dart:convert';
import 'dart:io';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/base_url.dart';
import 'auth_model.dart';
import 'register_model.dart';

class RegisterRepository {
  Box<RegisterEntity> get box => Hive.box<RegisterEntity>('registrations');

  /// Returns [LoginResponse] on success.
  /// Throws [Exception] with a user-facing message on validation errors (422).
  /// Returns null on other server errors.
  /// Throws [SocketException] / [HttpException] on network failure.
  Future<LoginResponse?> register(RegisterEntity entity) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl/api/auth/register');

    final response = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(entity.toJson()),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>? ?? body;
      return LoginResponse.fromJson(data);
    }

    if (response.statusCode == 422) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final errors = body['errors'] as Map<String, dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        final first = errors.values.first;
        final msg = first is List ? first.first as String : first.toString();
        throw Exception(msg);
      }
      throw Exception(body['message'] ?? 'Validation failed');
    }

    return null;
  }
}
