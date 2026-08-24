import 'package:flutter/material.dart';

import '../../shared/widgets/custom_toaster.dart';
import 'stock_transfer_model.dart';
import 'stock_transfer_repository.dart';

class StockTransferProvider with ChangeNotifier {
  final StockTransferRepository _repo = StockTransferRepository();

  List<StockTransferEntity> _all = [];
  bool _isLoading = false;
  bool _isActioning = false;
  int _statusFilter = 0; // 0=All  1=In transit  2=Received
  int _currentPage = 1;
  bool _hasMore = true;

  bool get isLoading => _isLoading;
  bool get isActioning => _isActioning;
  int get statusFilter => _statusFilter;

  int get inTransitCount =>
      _all.where((t) => t.status == 'in_transit').length;
  int get receivedCount =>
      _all.where((t) => t.status == 'received').length;
  int get cancelledCount =>
      _all.where((t) => t.status == 'cancelled').length;
  int get totalCount =>
      _repo.totalFromApi > 0 ? _repo.totalFromApi : _all.length;

  List<StockTransferEntity> get transfers {
    switch (_statusFilter) {
      case 1:
        return _all.where((t) => t.status == 'in_transit').toList();
      case 2:
        return _all.where((t) => t.status == 'received').toList();
      case 3:
        return _all.where((t) => t.status == 'cancelled').toList();
      default:
        return _all;
    }
  }

  void setFilter(int filter) {
    if (_statusFilter == filter) return;
    _statusFilter = filter;
    notifyListeners();
  }

  Future<void> loadTransfers({bool isRefresh = false}) async {
    if (isRefresh) {
      _currentPage = 1;
      _hasMore = true;
    }

    final cached = _repo.box.values.toList()
      ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    _all = cached;
    notifyListeners();

    if (!_hasMore || _isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      final fetched = await _repo.fetchFromApi(page: _currentPage);

      final updated = _repo.box.values.toList()
        ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      _all = updated;

      if (fetched.length < 20) {
        _hasMore = false;
      } else {
        _currentPage++;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTransfer({
    required int fromBranchId,
    required int toBranchId,
    required String transferDate,
    required List<Map<String, dynamic>> items,
    String? notes,
  }) async {
    _isActioning = true;
    notifyListeners();
    try {
      final ok = await _repo.create({
        'from_branch_id': fromBranchId,
        'to_branch_id': toBranchId,
        'transfer_date': transferDate,
        'notes': notes,
        'action': 'in_transit',
        'items': items,
      });
      if (ok) {
        AppToaster.success('Transfer created successfully');
        await loadTransfers(isRefresh: true);
      } else {
        AppToaster.error('Failed to create transfer');
      }
      return ok;
    } finally {
      _isActioning = false;
      notifyListeners();
    }
  }

  Future<bool> updateTransfer({
    required int id,
    required int fromBranchId,
    required int toBranchId,
    required String transferDate,
    required List<Map<String, dynamic>> items,
    String? notes,
  }) async {
    _isActioning = true;
    notifyListeners();
    try {
      final ok = await _repo.update(id, {
        'from_branch_id': fromBranchId,
        'to_branch_id': toBranchId,
        'transfer_date': transferDate,
        'notes': notes,
        'action': 'in_transit',
        'items': items,
      });
      if (ok) {
        AppToaster.success('Transfer updated successfully');
        await loadTransfers(isRefresh: true);
      } else {
        AppToaster.error('Failed to update transfer');
      }
      return ok;
    } finally {
      _isActioning = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> fetchDetail(int id) async {
    return await _repo.fetchDetail(id);
  }

  Future<bool> receiveTransfer(
    int id,
    List<Map<String, dynamic>> items, {
    String? notes,
  }) async {
    _isActioning = true;
    notifyListeners();
    try {
      final ok = await _repo.receiveTransfer(id, items, notes: notes);
      if (ok) {
        AppToaster.success('Transfer received successfully');
        await loadTransfers(isRefresh: true);
      } else {
        AppToaster.error('Failed to receive transfer');
      }
      return ok;
    } finally {
      _isActioning = false;
      notifyListeners();
    }
  }

  Future<bool> cancelTransfer(int id) async {
    _isActioning = true;
    notifyListeners();
    try {
      final ok = await _repo.cancelTransfer(id);
      if (ok) {
        AppToaster.success('Transfer cancelled');
        await loadTransfers(isRefresh: true);
      } else {
        AppToaster.error('Failed to cancel transfer');
      }
      return ok;
    } finally {
      _isActioning = false;
      notifyListeners();
    }
  }
}
