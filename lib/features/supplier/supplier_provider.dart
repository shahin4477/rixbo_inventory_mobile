import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../shared/widgets/custom_toaster.dart';
import 'supplier_model.dart';
import 'supplier_repository.dart';

class SupplierProvider with ChangeNotifier {
  final SupplierRepository _repo = SupplierRepository();
  List<SupplierEntity> _supplier = [];
  bool _isLoading = false;
  int _currentPage = 1;
  bool _hasMore = true;

  List<SupplierEntity> get supplier => _supplier;
  bool get isLoading => _isLoading;

  String _searchQuery = "";
  String _statusFilter = 'all';
  String get statusFilter => _statusFilter;

  int _total = 0;
  int get totalCount => _total;

  StreamSubscription? _connectivitySub;
  bool _syncStarted = false;
  bool _isSyncing = false;

  void setFilter(String filter) {
    if (_statusFilter == filter) return;
    _statusFilter = filter;
    loadSupplier(isRefresh: true);
  }

  Future<void> loadSupplier({bool isRefresh = false, String? search}) async {
    if (isRefresh) {
      _currentPage = 1;
      _hasMore = true;
      if (search != null) _searchQuery = search;
    }

    final localList = _repo.supplierBox.values
        .where((b) => b.syncStatus != "deleted")
        .toList();
    localList.sort((a, b) {
      if (!a.isSynced && b.isSynced) return -1;
      if (a.isSynced && !b.isSynced) return 1;
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });

    _supplier = _applyFilters(localList);
    _total = _repo.totalFromApi > 0
        ? _repo.totalFromApi
        : _repo.supplierBox.values
              .where((b) => b.syncStatus != "deleted")
              .length;
    notifyListeners();

    if (!_hasMore || _isLoading) return;

    _isLoading = true;

    try {
      final newData = await _repo.fetchSupplierFromApi(
        _currentPage,
        search: _searchQuery,
      );

      final updatedList = _repo.supplierBox.values
          .where((b) => b.syncStatus != "deleted")
          .toList();

      updatedList.sort((a, b) {
        if (!a.isSynced && b.isSynced) return -1;
        if (a.isSynced && !b.isSynced) return 1;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });

      _supplier = _applyFilters(updatedList);
      _total = _repo.totalFromApi > 0 ? _repo.totalFromApi : updatedList.length;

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

  List<SupplierEntity> _applyFilters(List<SupplierEntity> list) {
    var filtered = list;

    if (_statusFilter == 'active') {
      filtered = filtered.where((s) => s.status == 'active').toList();
    } else if (_statusFilter == 'inactive') {
      filtered = filtered.where((s) => s.status != 'active').toList();
    } else if (_statusFilter == 'hasBalance') {
      filtered = filtered.where((s) {
        final bal = double.tryParse(s.currentBalance ?? '0') ?? 0;
        return bal > 0;
      }).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((s) {
        final q = _searchQuery.toLowerCase();
        return (s.name?.toLowerCase().contains(q) == true) ||
            (s.companyName?.toLowerCase().contains(q) == true);
      }).toList();
    }

    return filtered;
  }

  Future<void> startSyncListener() async {
    if (_syncStarted) return;
    _syncStarted = true;

    syncPendingItems();

    _connectivitySub?.cancel();
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      if (results.any((r) => r != ConnectivityResult.none)) {
        syncPendingItems();
      }
    });
  }

  Future<void> syncPendingItems() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final items = _repo.supplierBox.values.toList();

      await Future.wait(
        items.map((b) async {
          if (b.syncStatus == "created") {
            final res = await _repo.storeSupplier(b);
            if (res != null) {
              b.id = res['id'];
              b.syncStatus = "synced";
              b.isSynced = true;
              await b.save();
            }
          } else if (b.syncStatus == "updated" && b.id != null) {
            final res = await _repo.updateSupplier(b);
            if (res) {
              b.syncStatus = "synced";
              b.isSynced = true;
              await b.save();
            }
          } else if (b.syncStatus == "deleted" && b.id != null) {
            final res = await _repo.deleteSupplier(b);
            if (res) await b.delete();
          }
        }),
      );
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> addSupplier({
    required String name,
    required String companyName,
    required String email,
    required String phone,
    required String address,
    required String status,
    required String openingBalance,
    required String currentBalance,
    String? paymentTerms,
    String? notes,
  }) async {
    final newSupplier = SupplierEntity(
      name: name,
      companyName: companyName,
      email: email,
      phone: phone,
      address: address,
      status: status,
      openingBalance: openingBalance,
      currentBalance: currentBalance,
      paymentTerms: paymentTerms,
      notes: notes,
      isSynced: false,
      syncStatus: "created",
    );
    await _repo.supplierBox.add(newSupplier);

    _supplier.insert(0, newSupplier);
    _total++;
    notifyListeners();

    AppToaster.success("Supplier Successfully Created");
    unawaited(syncPendingItems());
  }

  Future<void> updateSupplier({
    required SupplierEntity supplier,
    required String name,
    required String companyName,
    required String email,
    required String phone,
    required String address,
    required String status,
    required String openingBalance,
    required String currentBalance,
    String? paymentTerms,
    String? notes,
  }) async {
    supplier.name = name;
    supplier.companyName = companyName;
    supplier.email = email;
    supplier.phone = phone;
    supplier.address = address;
    supplier.status = status;
    supplier.openingBalance = openingBalance;
    supplier.currentBalance = currentBalance;
    supplier.paymentTerms = paymentTerms;
    supplier.notes = notes;
    supplier.isSynced = false;
    supplier.syncStatus = supplier.id == null ? "created" : "updated";

    await supplier.save();

    notifyListeners();
    AppToaster.success("Supplier Successfully Updated");
    unawaited(syncPendingItems());
  }

  Future<void> deleteSupplier(SupplierEntity supplier) async {
    _supplier.removeWhere((b) => b.key == supplier.key);
    if (_total > 0) _total--;
    notifyListeners();

    supplier.syncStatus = "deleted";
    supplier.isSynced = false;
    await supplier.save();

    AppToaster.success("Supplier Successfully Deleted");
    unawaited(syncPendingItems());
  }

  void disposeSync() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _syncStarted = false;
  }
}
