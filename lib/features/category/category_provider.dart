import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../shared/widgets/custom_toaster.dart';
import 'category_model.dart';
import 'category_repository.dart';

class CategoryProvider with ChangeNotifier {
  final CategoryRepository _repo = CategoryRepository();

  List<CategoryEntity> _categories = [];
  bool _isLoading = false;
  int _currentPage = 1;
  bool _hasMore = true;
  String _searchQuery = '';
  int _total = 0;

  List<CategoryEntity> get categories => _categories;
  bool get isLoading => _isLoading;
  int get totalCount => _total;

  StreamSubscription? _connectivitySub;
  bool _syncStarted = false;
  bool _isSyncing = false;

  Future<void> loadCategories({bool isRefresh = false, String? search}) async {
    if (isRefresh) {
      _currentPage = 1;
      _hasMore = true;
      if (search != null) _searchQuery = search;
    }

    final localList = _repo.box.values
        .where((c) => c.syncStatus != 'deleted')
        .toList();
    localList.sort((a, b) {
      if (!a.isSynced && b.isSynced) return -1;
      if (a.isSynced && !b.isSynced) return 1;
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
    _categories = _applySearch(localList);
    _total = _repo.totalFromApi > 0
        ? _repo.totalFromApi
        : _repo.box.values.where((c) => c.syncStatus != 'deleted').length;
    notifyListeners();

    if (!_hasMore || _isLoading) return;
    _isLoading = true;

    try {
      final newData = await _repo.fetchFromApi(_currentPage, search: _searchQuery);
      final updated = _repo.box.values
          .where((c) => c.syncStatus != 'deleted')
          .toList();
      updated.sort((a, b) {
        if (!a.isSynced && b.isSynced) return -1;
        if (a.isSynced && !b.isSynced) return 1;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });
      _categories = _applySearch(updated);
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

  List<CategoryEntity> _applySearch(List<CategoryEntity> list) {
    if (_searchQuery.isEmpty) return list;
    final q = _searchQuery.toLowerCase();
    return list.where((c) =>
        (c.name?.toLowerCase().contains(q) == true) ||
        (c.parentName?.toLowerCase().contains(q) == true) ||
        (c.description?.toLowerCase().contains(q) == true)).toList();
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
      await Future.wait(items.map((c) async {
        if (c.syncStatus == 'created') {
          final res = await _repo.store(c);
          if (res != null) {
            c.id = res['id'];
            c.syncStatus = 'synced';
            c.isSynced = true;
            await c.save();
          }
        } else if (c.syncStatus == 'updated' && c.id != null) {
          final ok = await _repo.update(c);
          if (ok) {
            c.syncStatus = 'synced';
            c.isSynced = true;
            await c.save();
          }
        } else if (c.syncStatus == 'deleted' && c.id != null) {
          final ok = await _repo.delete(c);
          if (ok) await c.delete();
        }
      }));
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> addCategory({
    required String name,
    int? parentId,
    String? parentName,
    String? description,
  }) async {
    final entity = CategoryEntity(
      name: name,
      parentId: parentId,
      parentName: parentName,
      description: (description?.trim().isEmpty ?? true) ? null : description!.trim(),
      isSynced: false,
      syncStatus: 'created',
    );
    await _repo.box.add(entity);
    _categories.insert(0, entity);
    _total++;
    notifyListeners();
    AppToaster.success('Category Successfully Created');
    unawaited(syncPending());
  }

  Future<void> updateCategory({
    required CategoryEntity category,
    required String name,
    int? parentId,
    String? parentName,
    String? description,
  }) async {
    category.name = name;
    category.parentId = parentId;
    category.parentName = parentName;
    category.description = (description?.trim().isEmpty ?? true) ? null : description!.trim();
    category.isSynced = false;
    category.syncStatus = category.id == null ? 'created' : 'updated';
    await category.save();
    notifyListeners();
    AppToaster.success('Category Successfully Updated');
    unawaited(syncPending());
  }

  Future<void> deleteCategory(CategoryEntity category) async {
    _categories.removeWhere((c) => c.key == category.key);
    if (_total > 0) _total--;
    notifyListeners();
    category.syncStatus = 'deleted';
    category.isSynced = false;
    await category.save();
    AppToaster.success('Category Successfully Deleted');
    unawaited(syncPending());
  }

  void disposeSync() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _syncStarted = false;
  }
}
