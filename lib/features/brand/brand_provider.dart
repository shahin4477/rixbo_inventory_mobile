import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../shared/widgets/custom_toaster.dart';
import 'brand_model.dart';
import 'brand_repository.dart';

class BrandProvider with ChangeNotifier {
  final BrandRepository _repo = BrandRepository();

  List<BrandEntity> _brands = [];
  bool _isLoading = false;
  int _currentPage = 1;
  bool _hasMore = true;
  String _searchQuery = '';
  int _total = 0;

  List<BrandEntity> get brands => _brands;
  bool get isLoading => _isLoading;
  int get totalCount => _total;

  StreamSubscription? _connectivitySub;
  bool _syncStarted = false;
  bool _isSyncing = false;

  Future<void> loadBrands({bool isRefresh = false, String? search}) async {
    if (isRefresh) {
      _currentPage = 1;
      _hasMore = true;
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
    _brands = _applySearch(localList);
    _total = _repo.totalFromApi > 0
        ? _repo.totalFromApi
        : _repo.box.values.where((b) => b.syncStatus != 'deleted').length;
    notifyListeners();

    if (!_hasMore || _isLoading) return;
    _isLoading = true;

    try {
      final newData = await _repo.fetchFromApi(_currentPage, search: _searchQuery);
      final updated = _repo.box.values
          .where((b) => b.syncStatus != 'deleted')
          .toList();
      updated.sort((a, b) {
        if (!a.isSynced && b.isSynced) return -1;
        if (a.isSynced && !b.isSynced) return 1;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });
      _brands = _applySearch(updated);
      _total = _repo.totalFromApi > 0 ? _repo.totalFromApi : updated.length;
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

  List<BrandEntity> _applySearch(List<BrandEntity> list) {
    if (_searchQuery.isEmpty) return list;
    final q = _searchQuery.toLowerCase();
    return list.where((b) =>
        (b.name?.toLowerCase().contains(q) == true) ||
        (b.description?.toLowerCase().contains(q) == true)).toList();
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

  Future<void> addBrand({
    required String name,
    String? description,
  }) async {
    final entity = BrandEntity(
      name: name,
      description: (description?.trim().isEmpty ?? true) ? null : description!.trim(),
      isSynced: false,
      syncStatus: 'created',
    );
    await _repo.box.add(entity);
    _brands.insert(0, entity);
    _total++;
    notifyListeners();
    AppToaster.success('Brand Successfully Created');
    unawaited(syncPending());
  }

  Future<void> updateBrand({
    required BrandEntity brand,
    required String name,
    String? description,
  }) async {
    brand.name = name;
    brand.description = (description?.trim().isEmpty ?? true) ? null : description!.trim();
    brand.isSynced = false;
    brand.syncStatus = brand.id == null ? 'created' : 'updated';
    await brand.save();
    notifyListeners();
    AppToaster.success('Brand Successfully Updated');
    unawaited(syncPending());
  }

  Future<void> deleteBrand(BrandEntity brand) async {
    _brands.removeWhere((b) => b.key == brand.key);
    if (_total > 0) _total--;
    notifyListeners();
    brand.syncStatus = 'deleted';
    brand.isSynced = false;
    await brand.save();
    AppToaster.success('Brand Successfully Deleted');
    unawaited(syncPending());
  }

  void disposeSync() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _syncStarted = false;
  }
}
