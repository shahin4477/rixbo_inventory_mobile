import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../shared/widgets/custom_toaster.dart';
import 'purchase_model.dart';
import 'purchase_repository.dart';

class PurchaseProvider with ChangeNotifier {
  final PurchaseRepository _repo = PurchaseRepository();

  List<PurchaseOrderEntity> _orders = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  int _currentPage = 1;
  bool _hasMore = true;
  int _total = 0;
  String _statusFilter = 'all';
  String _searchQuery = '';

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  int get total => _total;
  String get statusFilter => _statusFilter;

  StreamSubscription? _connectivitySub;
  bool _syncStarted = false;
  bool _isSyncing = false;

  List<PurchaseOrderEntity> get orders {
    var list = _orders;
    if (_statusFilter != 'all') {
      final target = PurchaseStatus.values.firstWhere(
        (e) => e.name == _statusFilter,
        orElse: () => PurchaseStatus.draft,
      );
      list = list.where((o) => o.status == target).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where(
            (o) =>
                (o.referenceNo?.toLowerCase().contains(q) ?? false) ||
                (o.supplierName?.toLowerCase().contains(q) ?? false),
          )
          .toList();
    }
    return list;
  }

  int get allCount => _orders.length;
  int get draftCount =>
      _orders.where((o) => o.status == PurchaseStatus.draft).length;
  int get orderedCount =>
      _orders.where((o) => o.status == PurchaseStatus.ordered).length;
  int get receivedCount =>
      _orders.where((o) => o.status == PurchaseStatus.received).length;
  int get completedCount =>
      _orders.where((o) => o.status == PurchaseStatus.completed).length;
  int get cancelledCount =>
      _orders.where((o) => o.status == PurchaseStatus.cancelled).length;

  void setFilter(String filter) {
    if (_statusFilter == filter) return;
    _statusFilter = filter;
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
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

  Future<void> loadPurchases({bool isRefresh = false, String? search}) async {
    if (isRefresh) {
      _currentPage = 1;
      _hasMore = true;
      if (search != null) _searchQuery = search;
    }

    // Show cached data immediately
    _refreshFromHive();

    if (!_hasMore || _isLoading) return;
    _isLoading = true;

    try {
      final newData =
          await _repo.fetchPurchases(_currentPage, search: _searchQuery);
      _refreshFromHive();
      _total = _repo.totalFromApi > 0
          ? _repo.totalFromApi
          : _repo.box.values.where((h) => h.syncStatus != 'deleted').length;
      if (newData.isEmpty) {
        _hasMore = false;
      } else {
        _currentPage++;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _refreshFromHive() {
    final local = _repo.box.values
        .where((h) => h.syncStatus != 'deleted')
        .toList();
    local.sort((a, b) {
      if (!a.isSynced && b.isSynced) return -1;
      if (a.isSynced && !b.isSynced) return 1;
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
    _orders = local.map((h) => h.toOrderEntity()).toList();
    _total = _repo.totalFromApi > 0
        ? _repo.totalFromApi
        : _repo.box.values.where((h) => h.syncStatus != 'deleted').length;
    notifyListeners();
  }

  Future<void> syncPending() async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      final pending = _repo.box.values
          .where((h) => h.syncStatus != 'synced')
          .toList();
      for (final h in pending) {
        if (h.syncStatus == 'created') {
          final order = h.toOrderEntity();
          final action = h.creationAction ?? 'draft';
          final created = await _repo.createPurchase(order, action);
          if (created != null) {
            h
              ..copyFromOrderEntity(created)
              ..isSynced = true
              ..syncStatus = 'synced'
              ..creationAction = null;
            await h.save();
            _refreshFromHive();
          }
        } else if (h.syncStatus == 'pending_ordered' && h.id != null) {
          final ok = await _repo.markOrdered(h.id!);
          if (ok) {
            h
              ..status = 'ordered'
              ..isSynced = true
              ..syncStatus = 'synced';
            await h.save();
            _refreshFromHive();
          }
        } else if (h.syncStatus == 'pending_cancelled' && h.id != null) {
          final ok = await _repo.cancelPurchase(h.id!);
          if (ok) {
            h
              ..status = 'cancelled'
              ..isSynced = true
              ..syncStatus = 'synced';
            await h.save();
            _refreshFromHive();
          }
        }
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<PurchaseOrderEntity?> createPurchase(
    PurchaseOrderEntity order,
    String action,
  ) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      // Save to Hive immediately (offline-first)
      final hive = PurchaseHiveEntity.fromOrderEntity(
        order,
        isSynced: false,
        syncStatus: 'created',
        creationAction: action,
      );
      await _repo.box.add(hive);
      _refreshFromHive();
      AppToaster.success('Purchase order created');

      // Sync in background
      unawaited(syncPending());
      return hive.toOrderEntity();
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  PurchaseOrderEntity? getLocalOrder(int id) {
    try {
      final h = _repo.box.values.firstWhere((h) => h.id == id);
      return h.toOrderEntity();
    } catch (_) {
      return null;
    }
  }

  Future<PurchaseOrderEntity?> fetchOrderDetail(int id) {
    return _repo.fetchSinglePurchase(id);
  }

  Future<PurchaseOrderEntity?> updatePurchase(
    PurchaseOrderEntity order,
    String action,
  ) async {
    if (order.id == null) return null;
    _isSubmitting = true;
    notifyListeners();
    try {
      final updated = await _repo.updatePurchase(order.id!, order, action);
      if (updated != null) {
        await _repo.upsertHive(updated);
        _refreshFromHive();
        AppToaster.success('Purchase order updated');
        return updated;
      } else {
        AppToaster.error('Failed to update — internet required');
        return null;
      }
    } on PurchaseApiException catch (e) {
      AppToaster.error(e.message);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> markOrdered(PurchaseOrderEntity order) async {
    if (order.id == null) return false;
    _isSubmitting = true;
    notifyListeners();
    try {
      final ok = await _repo.markOrdered(order.id!);
      if (ok) {
        // Update Hive
        final idx =
            _repo.box.values.toList().indexWhere((h) => h.id == order.id);
        if (idx != -1) {
          final h = _repo.box.getAt(idx)!;
          h
            ..status = 'ordered'
            ..isSynced = true
            ..syncStatus = 'synced';
          await h.save();
        }
        _refreshFromHive();
        AppToaster.success('Order marked as ordered');
      } else {
        // Queue for later if offline
        final idx =
            _repo.box.values.toList().indexWhere((h) => h.id == order.id);
        if (idx != -1) {
          final h = _repo.box.getAt(idx)!;
          h
            ..isSynced = false
            ..syncStatus = 'pending_ordered';
          await h.save();
          _refreshFromHive();
        }
        AppToaster.error('No connection — will sync when online');
      }
      return ok;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<PurchaseOrderEntity?> receivePurchase(
    PurchaseOrderEntity order,
    List<PurchaseItemEntity> receivingItems,
  ) async {
    if (order.id == null) return null;
    _isSubmitting = true;
    notifyListeners();
    try {
      final updated = await _repo.receivePurchase(order.id!, receivingItems);
      if (updated != null) {
        _refreshFromHive();
        AppToaster.success('Goods received successfully');
        return updated;
      } else {
        AppToaster.error('Failed to receive goods — internet required');
        return null;
      }
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<PurchaseOrderEntity?> recordPayment(
    PurchaseOrderEntity order,
    PurchasePaymentEntity payment,
  ) async {
    if (order.id == null) return null;
    _isSubmitting = true;
    notifyListeners();
    try {
      final updated = await _repo.recordPayment(order.id!, payment);
      if (updated != null) {
        _refreshFromHive();
        AppToaster.success('Payment recorded successfully');
        return updated;
      } else {
        AppToaster.error('Failed to record payment — internet required');
        return null;
      }
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> cancelPurchase(PurchaseOrderEntity order) async {
    if (order.id == null) return false;
    _isSubmitting = true;
    notifyListeners();
    try {
      final ok = await _repo.cancelPurchase(order.id!);
      if (ok) {
        final idx =
            _repo.box.values.toList().indexWhere((h) => h.id == order.id);
        if (idx != -1) {
          final h = _repo.box.getAt(idx)!;
          h
            ..status = 'cancelled'
            ..isSynced = true
            ..syncStatus = 'synced';
          await h.save();
        }
        _refreshFromHive();
        AppToaster.success('Purchase order cancelled');
      } else {
        // Queue for later
        final idx =
            _repo.box.values.toList().indexWhere((h) => h.id == order.id);
        if (idx != -1) {
          final h = _repo.box.getAt(idx)!;
          h
            ..isSynced = false
            ..syncStatus = 'pending_cancelled';
          await h.save();
          _refreshFromHive();
        }
        AppToaster.error('No connection — will sync when online');
      }
      return ok;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void addOrder(PurchaseOrderEntity order) {
    _orders.insert(0, order);
    _total++;
    notifyListeners();
  }

  void updateOrder(PurchaseOrderEntity updated) {
    _updateLocal(updated);
  }

  void _updateLocal(PurchaseOrderEntity updated) {
    final idx = _orders.indexWhere((o) => o.id == updated.id);
    if (idx >= 0) {
      _orders[idx] = updated;
    }
    notifyListeners();
  }

  void disposeSync() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _syncStarted = false;
  }
}
