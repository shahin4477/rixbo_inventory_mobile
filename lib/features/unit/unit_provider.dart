import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../shared/widgets/custom_toaster.dart';
import 'unit_model.dart';
import 'unit_repository.dart';

class UnitProvider with ChangeNotifier {
  final UnitRepository _repo = UnitRepository();

  List<UnitEntity> _units = [];
  bool _isLoading = false;
  String _searchQuery = '';
  int _total = 0;

  List<UnitEntity> get units => _units;
  bool get isLoading => _isLoading;
  int get totalCount => _total;

  StreamSubscription? _connectivitySub;
  bool _syncStarted = false;
  bool _isSyncing = false;

  Future<void> loadUnits({bool isRefresh = false, String? search}) async {
    if (isRefresh) {
      if (search != null) _searchQuery = search;
    }

    final localList = _repo.box.values
        .where((u) => u.syncStatus != 'deleted')
        .toList();
    localList.sort((a, b) {
      if (!a.isSynced && b.isSynced) return -1;
      if (a.isSynced && !b.isSynced) return 1;
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
    _units = _applySearch(localList);
    _total = _repo.totalFromApi > 0
        ? _repo.totalFromApi
        : _repo.box.values.where((u) => u.syncStatus != 'deleted').length;
    notifyListeners();

    if (_isLoading) return;
    _isLoading = true;

    try {
      await _repo.fetchFromApi(search: _searchQuery);
      final updated = _repo.box.values
          .where((u) => u.syncStatus != 'deleted')
          .toList();
      updated.sort((a, b) {
        if (!a.isSynced && b.isSynced) return -1;
        if (a.isSynced && !b.isSynced) return 1;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });
      _units = _applySearch(updated);
      _total = _repo.totalFromApi > 0 ? _repo.totalFromApi : updated.length;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<UnitEntity> _applySearch(List<UnitEntity> list) {
    if (_searchQuery.isEmpty) return list;
    final q = _searchQuery.toLowerCase();
    return list.where((u) =>
        (u.name?.toLowerCase().contains(q) == true) ||
        (u.shortName?.toLowerCase().contains(q) == true)).toList();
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
      final items = _repo.box.values.toList();
      await Future.wait(items.map((u) async {
        if (u.syncStatus == 'created') {
          final res = await _repo.store(u);
          if (res != null) {
            u.id = res['id'];
            u.syncStatus = 'synced';
            u.isSynced = true;
            await u.save();
          }
        } else if (u.syncStatus == 'updated' && u.id != null) {
          final ok = await _repo.update(u);
          if (ok) {
            u.syncStatus = 'synced';
            u.isSynced = true;
            await u.save();
          }
        } else if (u.syncStatus == 'deleted' && u.id != null) {
          final ok = await _repo.delete(u);
          if (ok) await u.delete();
        }
      }));
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> addUnit({
    required String name,
    required String shortName,
  }) async {
    final entity = UnitEntity(
      name: name,
      shortName: shortName,
      isSynced: false,
      syncStatus: 'created',
    );
    await _repo.box.add(entity);
    _units.insert(0, entity);
    _total++;
    notifyListeners();
    AppToaster.success('Unit Successfully Created');
    unawaited(syncPending());
  }

  Future<void> updateUnit({
    required UnitEntity unit,
    required String name,
    required String shortName,
  }) async {
    unit.name = name;
    unit.shortName = shortName;
    unit.isSynced = false;
    unit.syncStatus = unit.id == null ? 'created' : 'updated';
    await unit.save();
    notifyListeners();
    AppToaster.success('Unit Successfully Updated');
    unawaited(syncPending());
  }

  Future<void> deleteUnit(UnitEntity unit) async {
    _units.removeWhere((u) => u.key == unit.key);
    if (_total > 0) _total--;
    notifyListeners();
    unit.syncStatus = 'deleted';
    unit.isSynced = false;
    await unit.save();
    AppToaster.success('Unit Successfully Deleted');
    unawaited(syncPending());
  }

  void disposeSync() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _syncStarted = false;
  }
}
