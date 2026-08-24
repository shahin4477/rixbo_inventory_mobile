import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/base_url.dart';
import 'profile_model.dart';

class ProfileRepository {
  SharedPreferences? _prefs;
  String? _token;

  Future<void> _loadToken() async {
    _prefs ??= await SharedPreferences.getInstance();
    _token = _prefs!.getString('access_token');
  }

  Future<ProfileData?> getProfile() async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final res = await http
          .get(
            Uri.parse('$baseUrl/api/profile'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $_token',
            },
          )
          .timeout(const Duration(seconds: 20));

      if (res.statusCode == 200) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>?;
        if (data != null) return ProfileData.fromJson(data);
      }
    } catch (_) {}
    return null;
  }

  Future<ProfileData?> updateProfile({
    required String name,
    required String email,
    String? phone,
    String? address,
  }) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    try {
      final payload = <String, dynamic>{
        'name': name,
        'email': email,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (address != null && address.isNotEmpty) 'address': address,
      };

      final res = await http
          .post(
            Uri.parse('$baseUrl/api/profile'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_token',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 20));

      if (res.statusCode == 200) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        final data = body['data'] as Map<String, dynamic>?;
        if (data != null) return ProfileData.fromJson(data);
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    final result = <String, dynamic>{
      'success': false,
      'message': 'Please try again.',
    };

    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/api/auth/change-password'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_token',
            },
            body: jsonEncode({
              'current_password': currentPassword,
              'password': password,
              'password_confirmation': passwordConfirmation,
            }),
          )
          .timeout(const Duration(seconds: 20));

      final body = json.decode(res.body) as Map<String, dynamic>;

      if (res.statusCode == 200) {
        result['success'] = true;
        result['message'] = 'Password changed successfully.';
      } else {
        // Server responded and rejected the request (e.g. wrong current
        // password). This is NOT an offline error — surface it immediately.
        result['message'] = _extractErrorMessage(body);
      }
    } catch (_) {
      // Network/timeout failure — the device is effectively offline. The
      // provider uses this flag to queue the change for later sync.
      result['offline'] = true;
      result['message'] = 'An error occurred. Check your connection.';
    }

    return result;
  }

  Future<Map<String, dynamic>> deleteAccount({required String password}) async {
    await _loadToken();
    final baseUrl = await getBaseUrl();
    final result = <String, dynamic>{
      'success': false,
      'message': 'Please try again.',
    };

    try {
      final res = await http
          .delete(
            Uri.parse('$baseUrl/api/auth/account'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_token',
            },
            body: jsonEncode({'password': password}),
          )
          .timeout(const Duration(seconds: 20));

      if (res.statusCode == 200 || res.statusCode == 204) {
        result['success'] = true;
        result['message'] = 'Account deleted successfully.';
      } else {
        // Server responded and rejected the request (e.g. wrong password).
        // This is NOT an offline error — surface it immediately.
        final body = res.body.isNotEmpty
            ? json.decode(res.body) as Map<String, dynamic>
            : <String, dynamic>{};
        result['message'] = _extractErrorMessage(
          body,
          fallback: 'Failed to delete account. Please try again.',
        );
      }
    } catch (_) {
      // Network/timeout failure — the device is effectively offline. The
      // provider uses this flag to queue the deletion for later sync.
      result['offline'] = true;
      result['message'] = 'An error occurred. Check your connection.';
    }

    return result;
  }

  String _extractErrorMessage(
    Map<String, dynamic> body, {
    String fallback = 'Failed to change password. Please try again.',
  }) {
    if (body['message'] != null) {
      final message = body['message'].toString();
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
        return first.toString();
      }
      return message;
    }
    return fallback;
  }
}
