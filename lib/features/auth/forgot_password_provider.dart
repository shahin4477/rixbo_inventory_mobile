import 'package:flutter/material.dart';

import 'auth_repository.dart';

class ForgotPasswordProvider with ChangeNotifier {
  final AuthRepository _repository = AuthRepository();

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<String?> requestReset({required String email}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final message = await _repository.forgotPassword(email: email);
      _isLoading = false;
      notifyListeners();
      return message;
    } catch (e) {
      _error = _messageFor(e);
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<String?> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final message = await _repository.resetPassword(
        token: token,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      _isLoading = false;
      notifyListeners();
      return message;
    } catch (e) {
      _error = _messageFor(e);
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  String _messageFor(Object e) {
    if (e is Exception) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (msg.isNotEmpty) return msg;
    }
    return 'No internet. Please check your connection and try again.';
  }
}
