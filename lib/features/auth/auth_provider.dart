import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/storage/app_storage.dart';
import 'auth_model.dart';
import 'auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();

  bool _isLoading = false;
  String? _error;
  String? _userRole;
  int? _userRoleId;
  String? _userName;
  String? _userEmail;
  int? _userId;
  SharedPreferences? sharedPreferences;

  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get userRole => _userRole;
  int? get userRoleId => _userRoleId;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  int? get userId => _userId;

  AuthProvider() {
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    sharedPreferences = await SharedPreferences.getInstance();
  }

  Future<void> loadUserRole() async {
    final prefs = sharedPreferences ?? await SharedPreferences.getInstance();
    sharedPreferences = prefs;
    _userRole = prefs.getString('user_role');
    _userRoleId = prefs.getInt('user_role_id');
    _userName = prefs.getString('user_name');
    _userEmail = prefs.getString('user_email');
    _userId = prefs.getInt('user_id');
    notifyListeners();
  }

  Future<void> fetchUserDetails() async {
    final prefs = sharedPreferences ?? await SharedPreferences.getInstance();
    sharedPreferences = prefs;
    final token = prefs.getString('access_token');
    if (token == null || token.isEmpty) return;

    try {
      final data = await _repository.getUserDetails(token);
      if (data != null) {
        final raw = data['data'] ?? data;
        final user = UserData.fromJson(raw as Map<String, dynamic>);
        _userRole = user.role ?? 'user';
        _userRoleId = user.roleId;
        _userName = user.name;
        _userEmail = user.email;
        _userId = user.id;

        await AppStorage.saveUserData(
          role: _userRole,
          roleId: _userRoleId,
          name: _userName,
          email: _userEmail,
          userId: _userId,
        );
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> login({
    required String email,
    required String password,
    bool keepSignedIn = true,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.login(email: email, password: password);

      if (result != null && result.accessToken.isNotEmpty) {
        final prefs = sharedPreferences ?? await SharedPreferences.getInstance();
        sharedPreferences = prefs;
        await prefs.setString('access_token', result.accessToken);

        if (result.user != null) {
          _userRole = result.user!.role ?? 'user';
          _userRoleId = result.user!.roleId;
          _userName = result.user!.name;
          _userEmail = result.user!.email;
          _userId = result.user!.id;
        } else {
          _userRole = 'user';
        }

        await AppStorage.saveUserData(
          role: _userRole,
          roleId: _userRoleId,
          name: _userName,
          email: _userEmail,
          userId: _userId,
        );

        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = 'Invalid credentials. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      _error = 'Login failed. Please check your connection.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await AppStorage.clearAuth();
    _userRole = null;
    _userRoleId = null;
    _userName = null;
    _userEmail = null;
    _userId = null;
    notifyListeners();
  }
}
