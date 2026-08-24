import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'sale_model.dart';
import 'sales_history_repository.dart';

class SalesHistoryProvider with ChangeNotifier {
  final SalesHistoryRepository _repo = SalesHistoryRepository();

  List<SaleEntity> _sales = [];
  bool _isLoading = false;
  int _currentPage = 1;
  bool _hasMore = true;
  int _total = 0;
  String _searchQuery = '';

  bool get isLoading => _isLoading;
  int get total => _total;

  StreamSubscription? _connectivitySub;
  bool _syncStarted = false;

  List<SaleEntity> get sales {
    var list = _sales;
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where(
            (s) =>
                (s.referenceNo?.toLowerCase().contains(q) ?? false) ||
                (s.customerName?.toLowerCase().contains(q) ?? false) ||
                (s.cashierName?.toLowerCase().contains(q) ?? false),
          )
          .toList();
    }
    return list;
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> startAutoRefresh() async {
    if (_syncStarted) return;
    _syncStarted = true;
    _connectivitySub?.cancel();
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      if (results.any((r) => r != ConnectivityResult.none)) {
        loadSales(isRefresh: true);
      }
    });
  }

  Future<void> loadSales({bool isRefresh = false}) async {
    if (isRefresh) {
      _currentPage = 1;
      _hasMore = true;
    }

    _refreshFromHive();

    if (!_hasMore || _isLoading) return;
    _isLoading = true;
    notifyListeners();

    try {
      final fetched = await _repo.fetchSales(_currentPage, search: _searchQuery);
      _refreshFromHive();
      if (fetched.isEmpty) {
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
    final local = _repo.box.values.toList()
      ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    _sales = local.map((h) => h.toSaleEntity()).toList();
    _total = _repo.totalFromApi > 0 ? _repo.totalFromApi : local.length;
    notifyListeners();
  }

  void disposeSync() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _syncStarted = false;
  }
}
