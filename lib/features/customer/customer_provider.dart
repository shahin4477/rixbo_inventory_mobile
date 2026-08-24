import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../shared/widgets/custom_toaster.dart';
import 'customer_model.dart';
import 'customer_repository.dart';

class CustomerProvider with ChangeNotifier {
  final CustomerRepository _repo = CustomerRepository();
  List<CustomerEntity> _customers = [];
  bool _isLoading = false;
  int _currentPage = 1;
  bool _hasMore = true;

  List<CustomerEntity> get customers => _customers;
  bool get isLoading => _isLoading;

  String _searchQuery = "";
  String _groupFilter = 'all';
  String get groupFilter => _groupFilter;

  int _total = 0;
  int get totalCount => _total;

  StreamSubscription? _connectivitySub;
  bool _syncStarted = false;
  bool _isSyncing = false;

  void setFilter(String filter) {
    if (_groupFilter == filter) return;
    _groupFilter = filter;
    loadCustomers(isRefresh: true);
  }

  Future<void> loadCustomers({bool isRefresh = false, String? search}) async {
    if (isRefresh) {
      _currentPage = 1;
      _hasMore = true;
      if (search != null) _searchQuery = search;
    }

    final localList = _repo.customerBox.values
        .where((c) => c.syncStatus != "deleted")
        .toList();
    localList.sort((a, b) {
      if (!a.isSynced && b.isSynced) return -1;
      if (a.isSynced && !b.isSynced) return 1;
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });

    _customers = _applyFilters(localList);
    _total = _repo.totalFromApi > 0
        ? _repo.totalFromApi
        : _repo.customerBox.values
            .where((c) => c.syncStatus != "deleted")
            .length;
    notifyListeners();

    if (!_hasMore || _isLoading) return;

    _isLoading = true;

    try {
      final newData = await _repo.fetchCustomersFromApi(
        _currentPage,
        search: _searchQuery,
      );

      final updatedList = _repo.customerBox.values
          .where((c) => c.syncStatus != "deleted")
          .toList();
      updatedList.sort((a, b) {
        if (!a.isSynced && b.isSynced) return -1;
        if (a.isSynced && !b.isSynced) return 1;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });

      _customers = _applyFilters(updatedList);
      _total =
          _repo.totalFromApi > 0 ? _repo.totalFromApi : updatedList.length;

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

  List<CustomerEntity> _applyFilters(List<CustomerEntity> list) {
    var filtered = list;

    if (_groupFilter == 'vip') {
      filtered =
          filtered.where((c) => c.group?.toLowerCase() == 'vip').toList();
    } else if (_groupFilter == 'retail') {
      filtered =
          filtered.where((c) => c.group?.toLowerCase() == 'retail').toList();
    } else if (_groupFilter == 'wholesale') {
      filtered = filtered
          .where((c) => c.group?.toLowerCase() == 'wholesale')
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((c) {
        final q = _searchQuery.toLowerCase();
        return (c.name?.toLowerCase().contains(q) == true) ||
            (c.phone?.toLowerCase().contains(q) == true) ||
            (c.email?.toLowerCase().contains(q) == true);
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
      final items = _repo.customerBox.values.toList();
      await Future.wait(
        items.map((c) async {
          if (c.syncStatus == "created") {
            final res = await _repo.storeCustomer(c);
            if (res != null) {
              c.id = res['id'];
              c.syncStatus = "synced";
              c.isSynced = true;
              await c.save();
            }
          } else if (c.syncStatus == "updated" && c.id != null) {
            final res = await _repo.updateCustomer(c);
            if (res) {
              c.syncStatus = "synced";
              c.isSynced = true;
              await c.save();
            }
          } else if (c.syncStatus == "deleted" && c.id != null) {
            final res = await _repo.deleteCustomer(c);
            if (res) await c.delete();
          }
        }),
      );
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> addCustomer({
    required String name,
    required String phone,
    required String email,
    required String group,
    required String creditLimit,
    String? notes,
  }) async {
    final newCustomer = CustomerEntity(
      name: name,
      phone: phone,
      email: email,
      group: group,
      creditLimit: creditLimit,
      dueAmount: '0',
      loyaltyPoints: '0',
      notes: notes,
      isSynced: false,
      syncStatus: "created",
    );
    await _repo.customerBox.add(newCustomer);

    _customers.insert(0, newCustomer);
    _total++;
    notifyListeners();

    AppToaster.success("Customer Successfully Created");
    unawaited(syncPendingItems());
  }

  Future<void> updateCustomer({
    required CustomerEntity customer,
    required String name,
    required String phone,
    required String email,
    required String group,
    required String creditLimit,
    String? notes,
  }) async {
    customer.name = name;
    customer.phone = phone;
    customer.email = email;
    customer.group = group;
    customer.creditLimit = creditLimit;
    customer.notes = notes;
    customer.isSynced = false;
    customer.syncStatus = customer.id == null ? "created" : "updated";

    await customer.save();

    notifyListeners();
    AppToaster.success("Customer Successfully Updated");
    unawaited(syncPendingItems());
  }

  Future<void> deleteCustomer(CustomerEntity customer) async {
    _customers.removeWhere((c) => c.key == customer.key);
    if (_total > 0) _total--;
    notifyListeners();

    customer.syncStatus = "deleted";
    customer.isSynced = false;
    await customer.save();

    AppToaster.success("Customer Successfully Deleted");
    unawaited(syncPendingItems());
  }

  void disposeSync() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _syncStarted = false;
  }
}
