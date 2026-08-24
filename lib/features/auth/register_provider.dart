import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../core/storage/app_storage.dart';
import 'register_model.dart';
import 'register_repository.dart';

enum RegisterStatus { idle, loading, success, offlinePending, error }

class RegisterProvider with ChangeNotifier {
  final RegisterRepository _repo = RegisterRepository();

  RegisterStatus _status = RegisterStatus.idle;
  String? _error;

  RegisterStatus get status => _status;
  bool get isLoading => _status == RegisterStatus.loading;
  String? get error => _error;

  StreamSubscription? _connectivitySub;
  bool _syncStarted = false;
  bool _isSyncing = false;

  /// Saves to Hive first (offline-first), then attempts the API call.
  /// Returns true if the account was created and a token was received.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    // Don't create a duplicate pending entry for the same email
    final existing = _repo.box.values
        .where((e) => e.email == email && e.syncStatus == 'pending_register')
        .toList();
    for (final old in existing) {
      await old.delete();
    }

    final entity = RegisterEntity(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      isSynced: false,
      syncStatus: 'pending_register',
    );

    await _repo.box.add(entity);

    _status = RegisterStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final result = await _repo.register(entity);

      if (result != null && result.accessToken.isNotEmpty) {
        entity.accessToken = result.accessToken;
        entity.isSynced = true;
        entity.syncStatus = 'synced';
        entity.password = null;
        entity.passwordConfirmation = null;
        if (result.user != null) entity.id = result.user!.id;
        await entity.save();

        await AppStorage.saveToken(result.accessToken);
        if (result.user != null) {
          await AppStorage.saveUserData(
            role: result.user!.role ?? 'user',
            roleId: result.user!.roleId,
            name: result.user!.name,
            email: result.user!.email,
            userId: result.user!.id,
          );
        }

        _status = RegisterStatus.success;
        notifyListeners();
        return true;
      }

      _error = 'Registration failed. Please try again.';
      _status = RegisterStatus.error;
      notifyListeners();
      return false;
    } on Exception catch (e) {
      // Validation error from server (422) — remove pending entry
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (!_isNetworkError(e)) {
        await entity.delete();
        _error = msg;
        _status = RegisterStatus.error;
      } else {
        // Network error — keep pending entry for background sync
        _error = 'No internet. Registration saved and will complete when connected.';
        _status = RegisterStatus.offlinePending;
        startSyncListener();
      }
      notifyListeners();
      return false;
    }
  }

  bool _isNetworkError(Exception e) {
    return e is SocketException ||
        e.toString().contains('SocketException') ||
        e.toString().contains('TimeoutException') ||
        e.toString().contains('Connection refused') ||
        e.toString().contains('Network is unreachable');
  }

  void startSyncListener() {
    if (_syncStarted) return;
    _syncStarted = true;
    _connectivitySub?.cancel();
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      if (results.any((r) => r != ConnectivityResult.none)) syncPending();
    });
  }

  Future<void> syncPending() async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      final pending = _repo.box.values
          .where((e) => e.syncStatus == 'pending_register')
          .toList();
      for (final entity in pending) {
        try {
          final result = await _repo.register(entity);
          if (result != null && result.accessToken.isNotEmpty) {
            entity.accessToken = result.accessToken;
            entity.isSynced = true;
            entity.syncStatus = 'synced';
            entity.password = null;
            entity.passwordConfirmation = null;
            if (result.user != null) entity.id = result.user!.id;
            await entity.save();

            await AppStorage.saveToken(result.accessToken);
            if (result.user != null) {
              await AppStorage.saveUserData(
                role: result.user!.role ?? 'user',
                roleId: result.user!.roleId,
                name: result.user!.name,
                email: result.user!.email,
                userId: result.user!.id,
              );
            }
            _status = RegisterStatus.success;
            notifyListeners();
          }
        } catch (_) {}
      }
    } finally {
      _isSyncing = false;
    }
  }

  void reset() {
    _status = RegisterStatus.idle;
    _error = null;
    notifyListeners();
  }

  void disposeSync() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _syncStarted = false;
  }
}
