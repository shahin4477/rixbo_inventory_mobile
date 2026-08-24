import 'package:shared_preferences/shared_preferences.dart';

class AppStorage {
  static Future<void> savePermissions(Map<String, bool> permissions) async {
    final prefs = await SharedPreferences.getInstance();
    for (final entry in permissions.entries) {
      await prefs.setBool('perm_${entry.key}', entry.value);
    }
  }

  static Future<bool> getPermission(String route) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('perm_$route') ?? false;
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  static Future<void> saveUserData({
    String? role,
    int? roleId,
    String? name,
    String? email,
    int? userId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (role != null) await prefs.setString('user_role', role);
    if (roleId != null) await prefs.setInt('user_role_id', roleId);
    if (name != null) await prefs.setString('user_name', name);
    if (email != null) await prefs.setString('user_email', email);
    if (userId != null) await prefs.setInt('user_id', userId);
  }

  static Future<void> clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('user_role');
    await prefs.remove('user_role_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('user_id');
  }
}
