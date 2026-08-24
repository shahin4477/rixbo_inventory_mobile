import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../shared/widgets/custom_toaster.dart';
import 'branch_model.dart';
import 'branch_repository.dart';

class BranchProvider with ChangeNotifier {
  final BranchRepository _repo = BranchRepository();

  List<BranchEntity> _branches = [];
  bool _isLoading = false;
  String _searchQuery = '';
  int _total = 0;

  List<BranchEntity> get branches => _branches;
  bool get isLoading => _isLoading;
  int get totalCount => _total;

  StreamSubscription? _connectivitySub;
  bool _syncStarted = false;
  bool _isSyncing = false;

  Future<void> loadBranches({bool isRefresh = false, String? search}) async {
    if (isRefresh) {
      if (search != null) _searchQuery = search;
    }

    final localList = _repo.box.values
        .where((b) => b.syncStatus != 'deleted')
        .toList();
    localList.sort((a, b) {
      if (!a.isSynced && b.isSynced) return -1;
      if (a.isSynced && !b.isSynced) return 1;
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
    _branches = _applySearch(localList);
    _total = _repo.totalFromApi > 0
        ? _repo.totalFromApi
        : _repo.box.values.where((b) => b.syncStatus != 'deleted').length;
    notifyListeners();

    if (_isLoading) return;
    _isLoading = true;

    try {
      await _repo.fetchFromApi(search: _searchQuery);
      final updated = _repo.box.values
          .where((b) => b.syncStatus != 'deleted')
          .toList();
      updated.sort((a, b) {
        if (!a.isSynced && b.isSynced) return -1;
        if (a.isSynced && !b.isSynced) return 1;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });
      _branches = _applySearch(updated);
      _total = _repo.totalFromApi > 0 ? _repo.totalFromApi : updated.length;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<BranchEntity> _applySearch(List<BranchEntity> list) {
    if (_searchQuery.isEmpty) return list;
    final q = _searchQuery.toLowerCase();
    return list.where((b) =>
        (b.name?.toLowerCase().contains(q) == true) ||
        (b.code?.toLowerCase().contains(q) == true) ||
        (b.city?.toLowerCase().contains(q) == true)).toList();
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
      await Future.wait(items.map((b) async {
        if (b.syncStatus == 'created') {
          final res = await _repo.store(b);
          if (res != null) {
            b.id = res['id'];
            b.syncStatus = 'synced';
            b.isSynced = true;
            await b.save();
          }
        } else if (b.syncStatus == 'updated' && b.id != null) {
          final ok = await _repo.update(b);
          if (ok) {
            b.syncStatus = 'synced';
            b.isSynced = true;
            await b.save();
          }
        } else if (b.syncStatus == 'deleted' && b.id != null) {
          final ok = await _repo.delete(b);
          if (ok) await b.delete();
        }
      }));
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> addBranch({
    required String name,
    required String status,
    String? code,
    String? phone,
    String? email,
    String? address,
    String? city,
    String? area,
  }) async {
    final entity = BranchEntity(
      name: name,
      code: code,
      phone: phone,
      email: email,
      address: address,
      city: city,
      area: area,
      status: status,
      isSynced: false,
      syncStatus: 'created',
    );
    await _repo.box.add(entity);
    _branches.insert(0, entity);
    _total++;
    notifyListeners();
    AppToaster.success('Branch Successfully Created');
    unawaited(syncPending());
  }

  Future<void> updateBranch({
    required BranchEntity branch,
    required String name,
    required String status,
    String? code,
    String? phone,
    String? email,
    String? address,
    String? city,
    String? area,
  }) async {
    branch.name = name;
    branch.code = code;
    branch.phone = phone;
    branch.email = email;
    branch.address = address;
    branch.city = city;
    branch.area = area;
    branch.status = status;
    branch.isSynced = false;
    branch.syncStatus = branch.id == null ? 'created' : 'updated';
    await branch.save();
    notifyListeners();
    AppToaster.success('Branch Successfully Updated');
    unawaited(syncPending());
  }

  Future<void> deleteBranch(BranchEntity branch) async {
    _branches.removeWhere((b) => b.key == branch.key);
    if (_total > 0) _total--;
    notifyListeners();
    branch.syncStatus = 'deleted';
    branch.isSynced = false;
    await branch.save();
    AppToaster.success('Branch Successfully Deleted');
    unawaited(syncPending());
  }

  void disposeSync() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _syncStarted = false;
  }
}
