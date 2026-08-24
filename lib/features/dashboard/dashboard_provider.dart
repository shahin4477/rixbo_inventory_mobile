import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../product/product_model.dart';
import 'dashboard_model.dart';
import 'dashboard_repository.dart';

class DashboardProvider with ChangeNotifier {
  final DashboardRepository _repo = DashboardRepository();

  DashboardData? _data;
  bool _isLoading = false;
  bool _isOffline = false;

  DashboardData? get data => _data;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  bool get hasData => _data != null;
  DateTime? get lastCachedAt => _repo.lastCachedAt;

  Future<void> loadDashboard({bool isRefresh = false}) async {
    if (_isLoading) return;
    _isLoading = true;
    if (isRefresh) notifyListeners();

    final result = await _repo.fetchDashboard();
    if (result.data != null) {
      _data = result.data;
    }
    _isOffline = result.fromCache;

    _isLoading = false;
    notifyListeners();
  }

  /// Looks up a locally cached [ProductEntity] for a dashboard product row so
  /// tapping it can open the full product detail page when available.
  ProductEntity? findCachedProduct(int id) {
    if (!Hive.isBoxOpen('products')) return null;
    final box = Hive.box<ProductEntity>('products');
    for (final product in box.values) {
      if (product.id == id) return product;
    }
    return null;
  }
}
