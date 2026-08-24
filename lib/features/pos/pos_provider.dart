import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../shared/widgets/custom_toaster.dart';
import '../customer/customer_model.dart';
import 'pos_model.dart';
import 'pos_repository.dart';

class PosProvider with ChangeNotifier {
  final PosRepository _repo = PosRepository();

  // ─── Product grid ───────────────────────────────────────────────────

  List<PosProductEntity> _products = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  int _currentPage = 1;
  bool _hasMore = true;
  String _searchQuery = '';
  int? _categoryFilter;
  int? get categoryFilter => _categoryFilter;
  int? _brandFilter;
  int? get brandFilter => _brandFilter;

  List<PosProductEntity> get products {
    var filtered = _products;
    if (_categoryFilter != null) {
      filtered = filtered.where((p) => p.categoryId == _categoryFilter).toList();
    }
    if (_brandFilter != null) {
      filtered = filtered.where((p) => p.brandId == _brandFilter).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (p) =>
                (p.name?.toLowerCase().contains(q) ?? false) ||
                (p.sku?.toLowerCase().contains(q) ?? false) ||
                (p.barcode?.toLowerCase().contains(q) ?? false),
          )
          .toList();
    }
    return filtered;
  }

  Future<void> loadProducts({bool isRefresh = false, String? search}) async {
    if (isRefresh) {
      _currentPage = 1;
      _hasMore = true;
      if (search != null) _searchQuery = search;
    } else if (!_hasMore || _isLoading) {
      // Pagination calls (e.g. from a scroll listener) fire repeatedly while
      // near the bottom of the list; bail out before doing any work if a
      // fetch is already in flight or there's nothing left to load.
      return;
    }

    final localList = _repo.productBox.values.toList()
      ..sort((a, b) => (a.orderIndex ?? 0).compareTo(b.orderIndex ?? 0));
    _products = localList;
    notifyListeners();

    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    try {
      final newData = await _repo.fetchProducts(
        _currentPage,
        search: _searchQuery,
      );
      final updated = _repo.productBox.values.toList()
        ..sort((a, b) => (a.orderIndex ?? 0).compareTo(b.orderIndex ?? 0));
      _products = updated;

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

  void setCategoryFilter(int? categoryId) {
    _categoryFilter = categoryId;
    notifyListeners();
  }

  void setBrandFilter(int? brandId) {
    _brandFilter = brandId;
    notifyListeners();
  }

  Future<PosProductEntity?> scanByBarcode(String code) => _repo.scanBarcode(code);

  // ─── Customer search (picker sheet) ────────────────────────────────

  List<CustomerEntity> _customerResults = [];
  List<CustomerEntity> get customerResults => _customerResults;
  bool _customerSearching = false;
  bool get customerSearching => _customerSearching;

  Future<void> searchCustomers(String query) async {
    _customerSearching = true;
    notifyListeners();
    try {
      _customerResults = await _repo.searchPosCustomers(query);
    } finally {
      _customerSearching = false;
      notifyListeners();
    }
  }

  // ─── Cart ───────────────────────────────────────────────────────────

  final List<PosCartItem> _cart = [];
  List<PosCartItem> get cart => List.unmodifiable(_cart);
  bool get cartIsEmpty => _cart.isEmpty;
  int get cartCount => _cart.fold(0, (s, i) => s + i.quantity);

  CustomerEntity? _customer;
  CustomerEntity? get customer => _customer;

  String _discountType = 'flat';
  String get discountType => _discountType;
  double _discountInput = 0;
  double get discountInput => _discountInput;

  double _taxPercent = 0;
  double get taxPercent => _taxPercent;

  double _shippingAmount = 0;
  double get shippingAmount => _shippingAmount;

  int _loyaltyRedeem = 0;
  int get loyaltyRedeem => _loyaltyRedeem;

  String? _notes;
  String? get notes => _notes;

  int? _heldSaleId;
  int? get heldSaleId => _heldSaleId;

  void addToCart(PosProductEntity product) {
    if (product.outOfStock || product.id == null) return;
    final idx = _cart.indexWhere((c) => c.productId == product.id);
    if (idx != -1) {
      final cap = product.stock;
      if (cap == null || _cart[idx].quantity < cap) {
        _cart[idx].quantity++;
      }
    } else {
      _cart.add(
        PosCartItem(
          productId: product.id!,
          name: product.name ?? '—',
          sku: product.sku ?? '',
          unitPrice: product.priceFor(_customer?.group),
          quantity: 1,
          taxRate: product.taxRate ?? 0,
          taxType: product.taxType ?? 'exclusive',
          availableStock: product.stock,
          image: product.image,
        ),
      );
    }
    notifyListeners();
  }

  void incrementQty(int productId) {
    final idx = _cart.indexWhere((c) => c.productId == productId);
    if (idx == -1) return;
    final cap = _cart[idx].availableStock;
    if (cap == null || _cart[idx].quantity < cap) {
      _cart[idx].quantity++;
      notifyListeners();
    }
  }

  void decrementQty(int productId) {
    final idx = _cart.indexWhere((c) => c.productId == productId);
    if (idx == -1) return;
    if (_cart[idx].quantity > 1) {
      _cart[idx].quantity--;
    } else {
      _cart.removeAt(idx);
    }
    notifyListeners();
  }

  void removeLine(int productId) {
    _cart.removeWhere((c) => c.productId == productId);
    notifyListeners();
  }

  void clearCart() {
    _clearCartState();
    notifyListeners();
  }

  void setCustomer(CustomerEntity? c) {
    _customer = c;
    notifyListeners();
  }

  void setDiscountType(String type) {
    _discountType = type;
    notifyListeners();
  }

  void setDiscountInput(double v) {
    _discountInput = v < 0 ? 0 : v;
    notifyListeners();
  }

  void setTaxPercent(double v) {
    _taxPercent = v < 0 ? 0 : v;
    notifyListeners();
  }

  void setShippingAmount(double v) {
    _shippingAmount = v < 0 ? 0 : v;
    notifyListeners();
  }

  void setLoyaltyRedeem(int v) {
    final maxPoints = double.tryParse(_customer?.loyaltyPoints ?? '0')?.toInt() ?? 0;
    _loyaltyRedeem = v.clamp(0, maxPoints < 0 ? 0 : maxPoints);
    notifyListeners();
  }

  void setNotes(String? v) {
    _notes = v;
    notifyListeners();
  }

  double get subtotal => _cart.fold(0.0, (s, i) => s + i.lineTotal);

  double get discountValue =>
      _discountType == 'percent' ? subtotal * _discountInput / 100 : _discountInput;

  double get taxValue => subtotal * _taxPercent / 100;

  double get loyaltyValue => _loyaltyRedeem.toDouble();

  double get grandTotal {
    final v = subtotal - discountValue + taxValue + _shippingAmount - loyaltyValue;
    return v < 0 ? 0 : v;
  }

  // ─── Checkout / hold ────────────────────────────────────────────────

  Future<bool> completeSale(List<PosPayment> payments) async {
    if (_cart.isEmpty) return false;
    final sale = _buildSaleEntity('complete', payments: payments);

    try {
      final result = await _repo.checkout(sale);
      if (result == null) {
        AppToaster.error('Checkout failed — please try again');
        return false;
      }
      sale.id = result['id'];
      sale.isSynced = true;
      sale.syncStatus = 'synced';
      _deductStock();
      _clearCartState();
      AppToaster.success('Sale completed');
      notifyListeners();
      return true;
    } on PosNetworkException {
      sale.isSynced = false;
      sale.syncStatus = 'created';
      await _repo.pendingSaleBox.add(sale);
      _deductStock();
      _clearCartState();
      AppToaster.warning('Saved offline — will sync when back online');
      notifyListeners();
      unawaited(syncPendingItems());
      return true;
    } on PosApiException catch (e) {
      AppToaster.error(e.message);
      return false;
    }
  }

  Future<bool> holdCurrentSale() async {
    if (_cart.isEmpty) return false;
    final sale = _buildSaleEntity('hold', payments: const []);

    try {
      final result = await _repo.checkout(sale);
      if (result == null) {
        AppToaster.error('Hold failed — please try again');
        return false;
      }
      sale.id = result['id'];
      sale.isSynced = true;
      sale.syncStatus = 'synced';
      _clearCartState();
      AppToaster.success('Sale held');
      notifyListeners();
      return true;
    } on PosNetworkException {
      sale.isSynced = false;
      sale.syncStatus = 'created';
      await _repo.pendingSaleBox.add(sale);
      _clearCartState();
      AppToaster.warning('Held offline — will sync when back online');
      notifyListeners();
      unawaited(syncPendingItems());
      return true;
    } on PosApiException catch (e) {
      AppToaster.error(e.message);
      return false;
    }
  }

  PosSaleEntity _buildSaleEntity(
    String action, {
    required List<PosPayment> payments,
  }) {
    return PosSaleEntity(
      localRef: 'LOCAL-${DateTime.now().millisecondsSinceEpoch}',
      action: action,
      customerId: _customer?.id,
      customerName: _customer?.name,
      discountType: _discountType,
      discountAmount: double.parse(discountValue.toStringAsFixed(2)),
      taxAmount: double.parse(taxValue.toStringAsFixed(2)),
      shippingAmount: double.parse(_shippingAmount.toStringAsFixed(2)),
      loyaltyPointsRedeemed: _loyaltyRedeem,
      notes: _notes,
      heldSaleId: _heldSaleId,
      itemsJson: PosSaleEntity.toItemsJson(_cart),
      paymentsJson: PosSaleEntity.toPaymentsJson(payments),
      grandTotal: double.parse(grandTotal.toStringAsFixed(2)),
    );
  }

  void _deductStock() {
    for (final line in _cart) {
      final idx = _repo.productBox.values.toList().indexWhere(
        (p) => p.id == line.productId,
      );
      if (idx != -1) {
        final p = _repo.productBox.getAt(idx)!;
        final newStock = (p.stock ?? 0) - line.quantity;
        p.stock = newStock;
        p.outOfStock = newStock <= 0;
        p.save();
      }
    }
  }

  void _clearCartState() {
    _cart.clear();
    _customer = null;
    _discountType = 'flat';
    _discountInput = 0;
    _taxPercent = 0;
    _shippingAmount = 0;
    _loyaltyRedeem = 0;
    _notes = null;
    _heldSaleId = null;
  }

  // ─── Offline sync ───────────────────────────────────────────────────

  StreamSubscription? _connectivitySub;
  bool _syncStarted = false;
  bool _isSyncing = false;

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
      final items = _repo.pendingSaleBox.values
          .where((s) => s.syncStatus == 'created')
          .toList();
      await Future.wait(
        items.map((s) async {
          try {
            final result = await _repo.checkout(s);
            if (result != null) {
              s.id = result['id'];
              s.isSynced = true;
              s.syncStatus = 'synced';
              await s.save();
            }
          } on PosNetworkException {
            // Still offline — leave it queued, retry on next connectivity change.
          } on PosApiException {
            // Server rejected this payload; retrying it unchanged will keep
            // failing, so stop it from being picked up again.
            s.syncStatus = 'failed';
            await s.save();
          }
        }),
      );
    } finally {
      _isSyncing = false;
    }
  }

  void disposeSync() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _syncStarted = false;
  }

  // ─── Held sales ─────────────────────────────────────────────────────

  List<PosHeldSaleEntity> _heldSales = [];
  List<PosHeldSaleEntity> get heldSales => _heldSales;
  bool _heldLoading = false;
  bool get heldLoading => _heldLoading;

  Future<void> loadHeldSales() async {
    _heldSales = _repo.heldSaleBox.values.toList();
    notifyListeners();
    _heldLoading = true;
    notifyListeners();
    try {
      _heldSales = await _repo.fetchHeldSales(1);
    } finally {
      _heldLoading = false;
      notifyListeners();
    }
  }

  CustomerEntity? _findCustomerById(int? id) {
    if (id == null) return null;
    for (final c in _repo.customerBox.values) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<bool> resumeHeldSale(PosHeldSaleEntity held) async {
    final detail = held.id != null
        ? await _repo.fetchHeldSaleDetail(held.id!)
        : held;
    final source = detail ?? held;

    _cart
      ..clear()
      ..addAll(source.items);
    _customer =
        _findCustomerById(source.customerId) ??
        (source.customerName != null
            ? CustomerEntity(id: source.customerId, name: source.customerName)
            : null);
    _notes = source.notes;
    _loyaltyRedeem = source.loyaltyPointsRedeemed;
    _discountType = 'flat';
    _discountInput = source.discountAmount;
    _shippingAmount = source.shippingAmount;
    final s = subtotal;
    _taxPercent = s > 0 ? (source.taxAmount / s * 100) : 0;
    _heldSaleId = source.id;
    notifyListeners();
    return true;
  }

  Future<void> deleteHeldSale(PosHeldSaleEntity held) async {
    if (held.id == null) return;
    final ok = await _repo.deleteHeldSale(held.id!);
    if (ok) {
      _heldSales.removeWhere((h) => h.key == held.key);
      await held.delete();
      AppToaster.success('Held sale deleted');
      notifyListeners();
    } else {
      AppToaster.error('Failed to delete held sale');
    }
  }
}
