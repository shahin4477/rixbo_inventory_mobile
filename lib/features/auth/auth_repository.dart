import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/base_url.dart';
import 'auth_model.dart';

class AuthRepository {
  Future<LoginResponse?> login({
    required String email,
    required String password,
  }) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl/api/auth/login');

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data = json['data'] as Map<String, dynamic>? ?? json;
        return LoginResponse.fromJson(data);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Returns a user-facing success message from the server.
  /// Throws [Exception] with a user-facing message on validation errors (422).
  /// Network failures propagate as [SocketException] / [TimeoutException].
  Future<String> forgotPassword({required String email}) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl/api/auth/forgot-password');

    final response = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'email': email}),
        )
        .timeout(const Duration(seconds: 30));

    final body = jsonDecode(response.body) as Map<String, dynamic>? ?? {};

    if (response.statusCode == 200) {
      return (body['message'] as String?) ?? 'Password reset link sent to your email.';
    }

    if (response.statusCode == 422) {
      final errors = body['errors'] as Map<String, dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        final first = errors.values.first;
        final msg = first is List ? first.first as String : first.toString();
        throw Exception(msg);
      }
      throw Exception(body['message'] ?? 'Validation failed');
    }

    throw Exception(body['message'] ?? 'Something went wrong. Please try again.');
  }

  /// Returns a user-facing success message from the server.
  /// Throws [Exception] with a user-facing message on validation errors (422).
  /// Network failures propagate as [SocketException] / [TimeoutException].
  Future<String> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl/api/auth/reset-password');

    final response = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({
            'token': token,
            'email': email,
            'password': password,
            'password_confirmation': passwordConfirmation,
          }),
        )
        .timeout(const Duration(seconds: 30));

    final body = jsonDecode(response.body) as Map<String, dynamic>? ?? {};

    if (response.statusCode == 200) {
      return (body['message'] as String?) ?? 'Password reset successfully.';
    }

    if (response.statusCode == 422) {
      final errors = body['errors'] as Map<String, dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        final first = errors.values.first;
        final msg = first is List ? first.first as String : first.toString();
        throw Exception(msg);
      }
      throw Exception(body['message'] ?? 'Validation failed');
    }

    throw Exception(body['message'] ?? 'Something went wrong. Please try again.');
  }

  Future<Map<String, dynamic>?> getUserDetails(String token) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl/api/auth/me');

    try {
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
