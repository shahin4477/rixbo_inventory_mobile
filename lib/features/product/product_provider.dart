import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../shared/widgets/custom_toaster.dart';
import 'product_model.dart';
import 'product_repository.dart';

enum ProductFilter { all, active, inactive, lowStock }

class ProductProvider with ChangeNotifier {
  final ProductRepository _repo = ProductRepository();

  List<ProductEntity> _products = [];
  bool _isLoading = false;
  int _currentPage = 1;
  bool _hasMore = true;
  String _searchQuery = '';
  int _total = 0;
  ProductFilter _filter = ProductFilter.all;

  List<ProductEntity> get products => _products;
  bool get isLoading => _isLoading;
  int get totalCount => _total;
  ProductFilter get filter => _filter;

  StreamSubscription? _connectivitySub;
  bool _syncStarted = false;
  bool _isSyncing = false;

  void setFilter(ProductFilter f) {
    if (_filter == f) return;
    _filter = f;
    _applyAndNotify();
  }

  Future<void> loadProducts({bool isRefresh = false, String? search}) async {
    if (isRefresh) {
      _currentPage = 1;
      _hasMore = true;
      if (search != null) _searchQuery = search;
    }

    final localList = _repo.box.values
        .where((p) => p.syncStatus != 'deleted')
        .toList();
    localList.sort((a, b) {
      if (!a.isSynced && b.isSynced) return -1;
      if (a.isSynced && !b.isSynced) return 1;
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
    _products = _applyFilters(localList);
    _total = _repo.totalFromApi > 0
        ? _repo.totalFromApi
        : _repo.box.values.where((p) => p.syncStatus != 'deleted').length;
    notifyListeners();

    if (!_hasMore || _isLoading) return;
    _isLoading = true;

    try {
      final newData =
          await _repo.fetchFromApi(_currentPage, search: _searchQuery);
      final updated = _repo.box.values
          .where((p) => p.syncStatus != 'deleted')
          .toList();
      updated.sort((a, b) {
        if (!a.isSynced && b.isSynced) return -1;
        if (a.isSynced && !b.isSynced) return 1;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });
      _products = _applyFilters(updated);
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

  void _applyAndNotify() {
    final localList = _repo.box.values
        .where((p) => p.syncStatus != 'deleted')
        .toList();
    localList.sort((a, b) {
      if (!a.isSynced && b.isSynced) return -1;
      if (a.isSynced && !b.isSynced) return 1;
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
    _products = _applyFilters(localList);
    notifyListeners();
  }

  List<ProductEntity> _applyFilters(List<ProductEntity> list) {
    var result = list;
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where((p) =>
              (p.name?.toLowerCase().contains(q) == true) ||
              (p.sku?.toLowerCase().contains(q) == true) ||
              (p.categoryName?.toLowerCase().contains(q) == true) ||
              (p.brandName?.toLowerCase().contains(q) == true))
          .toList();
    }
    switch (_filter) {
      case ProductFilter.active:
        return result.where((p) => p.status == 'active').toList();
      case ProductFilter.inactive:
        return result.where((p) => p.status == 'inactive').toList();
      case ProductFilter.lowStock:
        return result
            .where((p) => p.isOutOfStock || p.isLowStock || p.isNegativeStock)
            .toList();
      case ProductFilter.all:
        return result;
    }
  }

  Future<void> startSyncListener() async {
    if (_syncStarted) return;
    _syncStarted = true;
    syncPending();
    _connectivitySub?.cancel();
    _connectivitySub =
        Connectivity().onConnectivityChanged.listen((results) {
      if (results.any((r) => r != ConnectivityResult.none)) syncPending();
    });
  }

  Future<void> syncPending() async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      final items = _repo.box.values.toList();
      await Future.wait(items.map((p) async {
        if (p.syncStatus == 'created') {
          final res = await _repo.store(p);
          if (res != null) {
            p.id = res['id'];
            p.syncStatus = 'synced';
            p.isSynced = true;
            await p.save();
          }
        } else if (p.syncStatus == 'updated' && p.id != null) {
          final ok = await _repo.update(p);
          if (ok) {
            p.syncStatus = 'synced';
            p.isSynced = true;
            await p.save();
          }
        } else if (p.syncStatus == 'deleted' && p.id != null) {
          final ok = await _repo.delete(p);
          if (ok) await p.delete();
        }
      }));
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> addProduct(ProductEntity entity) async {
    entity.isSynced = false;
    entity.syncStatus = 'created';
    await _repo.box.add(entity);
    _products.insert(0, entity);
    _total++;
    notifyListeners();
    AppToaster.success('Product Successfully Created');
    unawaited(syncPending());
  }

  Future<void> updateProduct(ProductEntity product) async {
    product.isSynced = false;
    product.syncStatus = product.id == null ? 'created' : 'updated';
    await product.save();
    notifyListeners();
    AppToaster.success('Product Successfully Updated');
    unawaited(syncPending());
  }

  Future<void> addProductWithImage(
      ProductEntity entity, File imageFile) async {
    final res = await _repo.storeWithImage(entity, imageFile);
    if (res != null) {
      entity.id = res['id'];
      entity.image = res['image'] as String?;
      entity.isSynced = true;
      entity.syncStatus = 'synced';
      await _repo.box.add(entity);
      _products.insert(0, entity);
      _total++;
      notifyListeners();
      AppToaster.success('Product Successfully Created');
    } else {
      await addProduct(entity);
    }
  }

  Future<void> updateProductWithImage(
      ProductEntity product, File imageFile) async {
    if (product.id != null) {
      final res = await _repo.updateWithImage(product, imageFile);
      if (res != null) {
        product.image = res['image'] as String?;
        product.isSynced = true;
        product.syncStatus = 'synced';
        await product.save();
        notifyListeners();
        AppToaster.success('Product Successfully Updated');
        return;
      }
    }
    await updateProduct(product);
  }

  Future<void> deleteProduct(ProductEntity product) async {
    _products.removeWhere((p) => p.key == product.key);
    if (_total > 0) _total--;
    notifyListeners();
    product.syncStatus = 'deleted';
    product.isSynced = false;
    await product.save();
    AppToaster.success('Product Successfully Deleted');
    unawaited(syncPending());
  }

  void disposeSync() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _syncStarted = false;
  }
}
