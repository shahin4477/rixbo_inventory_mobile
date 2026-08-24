import 'package:flutter/material.dart';

import '../../shared/widgets/custom_toaster.dart';
import 'damage_wastage_model.dart';
import 'damage_wastage_repository.dart';

class DamageWastageProvider with ChangeNotifier {
  final DamageWastageRepository _repo = DamageWastageRepository();

  List<DamageWastageEntity> _all = [];
  bool _isLoading = false;
  bool _isActioning = false;
  int _statusFilter = 0; // 0=All  1=Draft  2=Pending  3=Approved  4=Rejected
  int _currentPage = 1;
  bool _hasMore = true;
  String _searchQuery = '';

  bool get isLoading => _isLoading;
  bool get isActioning => _isActioning;
  int get statusFilter => _statusFilter;
  int get totalCount => _repo.totalFromApi > 0 ? _repo.totalFromApi : _all.length;

  int get draftCount => _all.where((e) => e.isDraft).length;
  int get pendingCount => _all.where((e) => e.isPending).length;
  int get approvedCount => _all.where((e) => e.isApproved).length;
  int get rejectedCount => _all.where((e) => e.isRejected).length;

  List<DamageWastageEntity> get records {
    List<DamageWastageEntity> list;
    switch (_statusFilter) {
      case 1:
        list = _all.where((e) => e.isDraft).toList();
        break;
      case 2:
        list = _all.where((e) => e.isPending).toList();
        break;
      case 3:
        list = _all.where((e) => e.isApproved).toList();
        break;
      case 4:
        list = _all.where((e) => e.isRejected).toList();
        break;
      default:
        list = _all;
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((e) =>
        (e.referenceNo ?? '').toLowerCase().contains(q) ||
        (e.reasonLabel).toLowerCase().contains(q)
      ).toList();
    }
    return list;
  }

  void setFilter(int filter) {
    if (_statusFilter == filter) return;
    _statusFilter = filter;
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadRecords({bool isRefresh = false}) async {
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

  Future<Map<String, dynamic>?> fetchDetail(int id) async {
    return await _repo.fetchDetail(id);
  }

  Future<bool> createRecord(Map<String, dynamic> payload) async {
    _isActioning = true;
    notifyListeners();
    try {
      final ok = await _repo.create(payload);
      if (ok) {
        AppToaster.success(payload['action'] == 'submit'
            ? 'Record submitted for approval'
            : 'Draft saved');
        await loadRecords(isRefresh: true);
      } else {
        AppToaster.error('Failed to save damage record');
      }
      return ok;
    } finally {
      _isActioning = false;
      notifyListeners();
    }
  }

  Future<bool> submitRecord(int id) async {
    _isActioning = true;
    notifyListeners();
    try {
      final ok = await _repo.submit(id);
      if (ok) {
        AppToaster.success('Record submitted for approval');
        await loadRecords(isRefresh: true);
      } else {
        AppToaster.error('Failed to submit record');
      }
      return ok;
    } finally {
      _isActioning = false;
      notifyListeners();
    }
  }

  Future<bool> approve(int id) async {
    _isActioning = true;
    notifyListeners();
    try {
      final ok = await _repo.approve(id);
      if (ok) {
        AppToaster.success('Record approved — stock reduced');
        await loadRecords(isRefresh: true);
      } else {
        AppToaster.error('Failed to approve record');
      }
      return ok;
    } finally {
      _isActioning = false;
      notifyListeners();
    }
  }

  Future<bool> reject(int id, {required String reason}) async {
    _isActioning = true;
    notifyListeners();
    try {
      final ok = await _repo.reject(id, reason: reason);
      if (ok) {
        AppToaster.success('Record rejected');
        await loadRecords(isRefresh: true);
      } else {
        AppToaster.error('Failed to reject record');
      }
      return ok;
    } finally {
      _isActioning = false;
      notifyListeners();
    }
  }

  Future<bool> deleteRecord(int id) async {
    _isActioning = true;
    notifyListeners();
    try {
      final ok = await _repo.delete(id);
      if (ok) {
        AppToaster.success('Record deleted');
        await loadRecords(isRefresh: true);
      } else {
        AppToaster.error('Failed to delete record');
      }
      return ok;
    } finally {
      _isActioning = false;
      notifyListeners();
    }
  }
}
