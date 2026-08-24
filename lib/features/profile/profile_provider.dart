import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/app_storage.dart';
import '../../core/utils/app_keys.dart';
import '../../shared/widgets/custom_toaster.dart';
import '../auth/auth_repository.dart';
import '../auth/login_page.dart';
import 'account_delete_model.dart';
import 'password_change_model.dart';
import 'profile_model.dart';
import 'profile_repository.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileRepository _repo = ProfileRepository();

  ProfileData? _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isChangingPassword = false;
  bool _isDeletingAccount = false;
  String? _error;

  StreamSubscription? _connectivitySub;
  bool _syncStarted = false;
  bool _isSyncing = false;

  ProfileData? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isChangingPassword => _isChangingPassword;
  bool get isDeletingAccount => _isDeletingAccount;
  String? get error => _error;

  Box<PasswordChangeEntity> get _pwBox =>
      Hive.box<PasswordChangeEntity>('password_changes');

  Box<AccountDeleteEntity> get _delBox =>
      Hive.box<AccountDeleteEntity>('account_delete_requests');

  /// True when a password change is waiting offline to be synced.
  bool get hasPendingPasswordChange =>
      _pwBox.values.any((e) => e.syncStatus == 'pending');

  /// True when an account deletion is waiting offline to be synced.
  bool get hasPendingAccountDeletion =>
      _delBox.values.any((e) => e.syncStatus == 'pending');

  Future<void> loadProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _repo.getProfile();
      if (data != null) {
        _profile = data;
        await _persistLocally(data);
      }
    } catch (_) {
      _error = 'Failed to load profile';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
    String? phone,
    String? address,
  }) async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      final updated = await _repo.updateProfile(
        name: name,
        email: email,
        phone: phone,
        address: address,
      );
      if (updated != null) {
        _profile = updated;
        await _persistLocally(updated);
        _isSaving = false;
        notifyListeners();
        return true;
      }
      _error = 'Update failed. Please try again.';
    } catch (_) {
      _error = 'An error occurred. Check your connection.';
    }

    _isSaving = false;
    notifyListeners();
    return false;
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    _isChangingPassword = true;
    _error = null;
    notifyListeners();

    // Offline-first: if there is no connectivity, queue the change locally and
    // let the connectivity listener push it to the server later.
    final connectivity = await Connectivity().checkConnectivity();
    final isOffline = connectivity.every((r) => r == ConnectivityResult.none);
    if (isOffline) {
      await _queuePasswordChange(
        currentPassword: currentPassword,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      _isChangingPassword = false;
      notifyListeners();
      return _queuedResult();
    }

    try {
      final result = await _repo.changePassword(
        currentPassword: currentPassword,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      if (result['success'] == true) {
        // The server rotates/invalidates the auth token after a password
        // change, so re-authenticate with the new password to keep the
        // session valid for subsequent requests.
        await _refreshTokenAfterPasswordChange(password);
        await _clearQueue();
        _isChangingPassword = false;
        notifyListeners();
        return result;
      }

      // The network dropped mid-request — treat it as offline and queue.
      if (result['offline'] == true) {
        await _queuePasswordChange(
          currentPassword: currentPassword,
          password: password,
          passwordConfirmation: passwordConfirmation,
        );
        _isChangingPassword = false;
        notifyListeners();
        return _queuedResult();
      }

      // Server rejected the request (e.g. wrong current password) — surface it.
      _isChangingPassword = false;
      notifyListeners();
      return result;
    } catch (_) {
      await _queuePasswordChange(
        currentPassword: currentPassword,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      _isChangingPassword = false;
      notifyListeners();
      return _queuedResult();
    }
  }

  Map<String, dynamic> _queuedResult() => {
        'success': true,
        'queued': true,
        'message':
            'You are offline. Your password will be updated automatically once you are back online.',
      };

  Future<Map<String, dynamic>> deleteAccount({required String password}) async {
    _isDeletingAccount = true;
    _error = null;
    notifyListeners();

    // Offline-first: if there is no connectivity, queue the deletion locally
    // and let the connectivity listener push it to the server later.
    final connectivity = await Connectivity().checkConnectivity();
    final isOffline = connectivity.every((r) => r == ConnectivityResult.none);
    if (isOffline) {
      await _queueAccountDeletion(password);
      _isDeletingAccount = false;
      notifyListeners();
      return _queuedDeleteResult();
    }

    try {
      final result = await _repo.deleteAccount(password: password);

      if (result['success'] == true) {
        await _clearDeleteQueue();
        await AppStorage.clearAuth();
        _isDeletingAccount = false;
        notifyListeners();
        return result;
      }

      // The network dropped mid-request — treat it as offline and queue.
      if (result['offline'] == true) {
        await _queueAccountDeletion(password);
        _isDeletingAccount = false;
        notifyListeners();
        return _queuedDeleteResult();
      }

      // Server rejected the request (e.g. wrong password) — surface it.
      _isDeletingAccount = false;
      notifyListeners();
      return result;
    } catch (_) {
      await _queueAccountDeletion(password);
      _isDeletingAccount = false;
      notifyListeners();
      return _queuedDeleteResult();
    }
  }

  Map<String, dynamic> _queuedDeleteResult() => {
        'success': true,
        'queued': true,
        'message':
            'You are offline. Your account will be deleted automatically once you are back online.',
      };

  /// Stores a single pending account deletion. Only the latest request is kept.
  Future<void> _queueAccountDeletion(String password) async {
    await _clearDeleteQueue();
    await _delBox.add(
      AccountDeleteEntity(
        password: password,
        isSynced: false,
        syncStatus: 'pending',
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
  }

  Future<void> _clearDeleteQueue() async {
    if (_delBox.isNotEmpty) await _delBox.clear();
  }

  /// Stores a single pending password change. Only the latest request is kept.
  Future<void> _queuePasswordChange({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _clearQueue();
    await _pwBox.add(
      PasswordChangeEntity(
        currentPassword: currentPassword,
        newPassword: password,
        passwordConfirmation: passwordConfirmation,
        isSynced: false,
        syncStatus: 'pending',
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
  }

  Future<void> _clearQueue() async {
    if (_pwBox.isNotEmpty) await _pwBox.clear();
  }

  Future<void> startSyncListener() async {
    if (_syncStarted) return;
    _syncStarted = true;
    syncPending();
    _connectivitySub?.cancel();
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      if (results.any((r) => r != ConnectivityResult.none)) syncPending();
    });
  }

  Future<void> syncPending() async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      // Account deletion is terminal — if one is pending, resolve it first
      // and skip password sync, since a deleted account has nothing left to sync.
      if (await _syncPendingAccountDeletion()) return;

      final items =
          _pwBox.values.where((e) => e.syncStatus == 'pending').toList();
      for (final e in items) {
        final result = await _repo.changePassword(
          currentPassword: e.currentPassword,
          password: e.newPassword,
          passwordConfirmation: e.passwordConfirmation,
        );

        if (result['success'] == true) {
          await _refreshTokenAfterPasswordChange(e.newPassword);
          await e.delete();
          AppToaster.success('Your queued password change has been applied.');
        } else if (result['offline'] == true) {
          // Still offline — keep it pending and retry on next connectivity.
        } else {
          // Server rejected it (e.g. wrong current password). Drop it from the
          // queue so it doesn't retry forever, and tell the user.
          final reason = result['message']?.toString();
          await e.delete();
          AppToaster.error(reason ?? 'Queued password change failed.');
        }
      }
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  /// Returns true if the account was deleted (or the pending request was
  /// resolved) during this sync pass, so the caller can stop early.
  Future<bool> _syncPendingAccountDeletion() async {
    final items =
        _delBox.values.where((e) => e.syncStatus == 'pending').toList();
    if (items.isEmpty) return false;

    final e = items.first;
    final result = await _repo.deleteAccount(password: e.password);

    if (result['success'] == true) {
      await e.delete();
      await AppStorage.clearAuth();
      AppToaster.success('Your queued account deletion has been applied.');
      navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
      return true;
    }

    if (result['offline'] == true) {
      // Still offline — keep it pending and retry on next connectivity.
      return false;
    }

    // Server rejected it (e.g. wrong password). Drop it from the queue so it
    // doesn't retry forever, and tell the user.
    final reason = result['message']?.toString();
    await e.delete();
    AppToaster.error(reason ?? 'Queued account deletion failed.');
    return false;
  }

  void disposeSync() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _syncStarted = false;
  }

  Future<void> _persistLocally(ProfileData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', data.name);
    await prefs.setString('user_email', data.email);
  }

  Future<void> _refreshTokenAfterPasswordChange(String newPassword) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('user_email');
      if (email == null || email.isEmpty) return;

      final login = await AuthRepository().login(
        email: email,
        password: newPassword,
      );
      if (login != null && login.accessToken.isNotEmpty) {
        await AppStorage.saveToken(login.accessToken);
      }
    } catch (_) {}
  }
}
