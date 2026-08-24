import 'dart:convert';

import 'package:hive/hive.dart';

part 'pos_model.g.dart';

const Map<String, String> posPaymentMethods = {
  'cash': 'Cash',
  'card': 'Card',
  'mobile_banking': 'Mobile Banking',
  'store_credit': 'Store Credit',
};

// ─── POS product cache ─────────────────────────────────────────────────────

@HiveType(typeId: 53)
class PosProductEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? sku;

  @HiveField(3)
  String? barcode;

  @HiveField(4)
  int? categoryId;

  @HiveField(5)
  int? brandId;

  @HiveField(6)
  double? retailPrice;

  @HiveField(7)
  double? wholesalePrice;

  @HiveField(8)
  double? vipPrice;

  @HiveField(9)
  double? taxRate;

  @HiveField(10)
  String? taxType;

  @HiveField(11)
  String? unit;

  @HiveField(12)
  String? image;

  @HiveField(13)
  int? stock;

  @HiveField(14)
  bool outOfStock;

  @HiveField(15)
  String branchStocksJson;

  @HiveField(16)
  int? orderIndex;

  PosProductEntity({
    this.id,
    this.name,
    this.sku,
    this.barcode,
    this.categoryId,
    this.brandId,
    this.retailPrice,
    this.wholesalePrice,
    this.vipPrice,
    this.taxRate,
    this.taxType,
    this.unit,
    this.image,
    this.stock,
    this.outOfStock = false,
    this.branchStocksJson = '{}',
    this.orderIndex,
  });

  Map<String, int> get branchStocks {
    try {
      final decoded = jsonDecode(branchStocksJson);
      if (decoded is Map) {
        return decoded.map(
          (k, v) => MapEntry(k.toString(), (v as num).toInt()),
        );
      }
    } catch (_) {}
    return {};
  }

  double priceFor(String? customerGroup) {
    switch ((customerGroup ?? 'retail').toLowerCase()) {
      case 'vip':
        return vipPrice ?? retailPrice ?? 0;
      case 'wholesale':
        return wholesalePrice ?? retailPrice ?? 0;
      default:
        return retailPrice ?? 0;
    }
  }

  factory PosProductEntity.fromJson(Map<String, dynamic> json) {
    final rawBranchStocks = json['branch_stocks'];
    return PosProductEntity(
      id: json['id'],
      name: json['name'],
      sku: json['sku'],
      barcode: json['barcode'],
      categoryId: json['category_id'],
      brandId: json['brand_id'],
      retailPrice: (json['retail_price'] as num?)?.toDouble(),
      wholesalePrice: (json['wholesale_price'] as num?)?.toDouble(),
      vipPrice: (json['vip_price'] as num?)?.toDouble(),
      taxRate: (json['tax_rate'] as num?)?.toDouble(),
      taxType: json['tax_type'],
      unit: json['unit'],
      image: json['image'],
      stock: json['stock'],
      outOfStock: json['out_of_stock'] == true,
      branchStocksJson: rawBranchStocks is Map
          ? jsonEncode(rawBranchStocks)
          : '{}',
    );
  }
}

// ─── Cart line (in-memory only) ────────────────────────────────────────────

class PosCartItem {
  final int productId;
  String name;
  String sku;
  double unitPrice;
  int quantity;
  double taxRate;
  String taxType;
  int? availableStock;
  String? image;

  PosCartItem({
    required this.productId,
    required this.name,
    this.sku = '',
    required this.unitPrice,
    this.quantity = 1,
    this.taxRate = 0,
    this.taxType = 'exclusive',
    this.availableStock,
    this.image,
  });

  double get lineSubtotal => unitPrice * quantity;

  double get taxAmount {
    if (taxRate <= 0) return 0;
    if (taxType == 'inclusive') {
      return lineSubtotal - (lineSubtotal / (1 + taxRate / 100));
    }
    return lineSubtotal * taxRate / 100;
  }

  double get lineTotal =>
      taxType == 'inclusive' ? lineSubtotal : lineSubtotal + taxAmount;

  Map<String, dynamic> toCheckoutItemJson() => {
    'product_id': productId,
    'quantity': quantity,
    'unit_price': unitPrice,
    'discount_amount': 0,
    'tax_rate': taxRate,
    'tax_amount': double.parse(taxAmount.toStringAsFixed(2)),
    'line_total': double.parse(lineTotal.toStringAsFixed(2)),
  };

  Map<String, dynamic> toHiveJson() => {
    'product_id': productId,
    'name': name,
    'sku': sku,
    'unit_price': unitPrice,
    'quantity': quantity,
    'tax_rate': taxRate,
    'tax_type': taxType,
    'available_stock': availableStock,
    'image': image,
  };

  factory PosCartItem.fromHiveJson(Map<String, dynamic> json) => PosCartItem(
    productId: json['product_id'] ?? 0,
    name: json['name'] ?? '—',
    sku: json['sku'] ?? '',
    unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
    quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    taxRate: (json['tax_rate'] as num?)?.toDouble() ?? 0,
    taxType: json['tax_type'] ?? 'exclusive',
    availableStock: json['available_stock'],
    image: json['image'],
  );

  factory PosCartItem.fromApiJson(Map<String, dynamic> json) {
    final product = json['product'] as Map<String, dynamic>?;
    return PosCartItem(
      productId: json['product_id'] ?? product?['id'] ?? 0,
      name: product?['name'] ?? json['product_name'] ?? '—',
      sku: product?['sku'] ?? json['product_sku'] ?? '',
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      taxRate: (json['tax_rate'] as num?)?.toDouble() ?? 0,
      taxType: json['tax_type'] ?? 'exclusive',
      image: product?['image'],
    );
  }
}

// ─── Payment row (in-memory only) ──────────────────────────────────────────

class PosPayment {
  String method;
  double amount;
  String? referenceNo;
  String? notes;

  PosPayment({
    this.method = 'cash',
    this.amount = 0,
    this.referenceNo,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'method': method,
    'amount': amount,
    'reference_no': referenceNo ?? '',
    'notes': notes ?? '',
  };

  factory PosPayment.fromHiveJson(Map<String, dynamic> json) => PosPayment(
    method: json['method'] ?? 'cash',
    amount: (json['amount'] as num?)?.toDouble() ?? 0,
    referenceNo: json['reference_no'],
    notes: json['notes'],
  );
}

// ─── Offline queue entity — checkout ('complete') and hold ('hold') ───────

@HiveType(typeId: 54)
class PosSaleEntity extends HiveObject {
  @HiveField(0)
  String localRef;

  @HiveField(1)
  int? id;

  @HiveField(2)
  String action;

  @HiveField(3)
  int? customerId;

  @HiveField(4)
  String? customerName;

  @HiveField(5)
  String discountType;

  @HiveField(6)
  double discountAmount;

  @HiveField(7)
  double taxAmount;

  @HiveField(8)
  int loyaltyPointsRedeemed;

  @HiveField(9)
  String? notes;

  @HiveField(10)
  int? heldSaleId;

  @HiveField(11)
  String itemsJson;

  @HiveField(12)
  String paymentsJson;

  @HiveField(13)
  double grandTotal;

  @HiveField(14)
  bool isSynced;

  @HiveField(15)
  String syncStatus;

  @HiveField(16)
  int? orderIndex;

  @HiveField(17)
  String createdAt;

  @HiveField(18, defaultValue: 0.0)
  double shippingAmount;

  PosSaleEntity({
    required this.localRef,
    this.id,
    this.action = 'complete',
    this.customerId,
    this.customerName,
    this.discountType = 'flat',
    this.discountAmount = 0,
    this.taxAmount = 0,
    this.loyaltyPointsRedeemed = 0,
    this.notes,
    this.heldSaleId,
    this.itemsJson = '[]',
    this.paymentsJson = '[]',
    this.grandTotal = 0,
    this.isSynced = false,
    this.syncStatus = 'created',
    this.orderIndex,
    String? createdAt,
    this.shippingAmount = 0,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  List<PosCartItem> get items {
    try {
      return (jsonDecode(itemsJson) as List)
          .map((j) => PosCartItem.fromHiveJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  List<PosPayment> get payments {
    try {
      return (jsonDecode(paymentsJson) as List)
          .map((j) => PosPayment.fromHiveJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Map<String, dynamic> toCheckoutJson() => {
    'action': action,
    'customer_id': customerId,
    'discount_type': discountType,
    'discount_amount': discountAmount,
    'tax_amount': taxAmount,
    'shipping_amount': shippingAmount,
    'loyalty_points_redeemed': loyaltyPointsRedeemed,
    'notes': notes,
    'held_sale_id': heldSaleId,
    'items': items.map((i) => i.toCheckoutItemJson()).toList(),
    'grand_total': double.parse(grandTotal.toStringAsFixed(2)),
    if (action == 'complete')
      'payments': payments.map((p) => p.toJson()).toList(),
  };

  static String toItemsJson(List<PosCartItem> items) =>
      jsonEncode(items.map((i) => i.toHiveJson()).toList());

  static String toPaymentsJson(List<PosPayment> payments) =>
      jsonEncode(payments.map((p) => p.toJson()).toList());
}

// ─── Held-sale list cache (read-only, for offline viewing) ────────────────

@HiveType(typeId: 55)
class PosHeldSaleEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? referenceNo;

  @HiveField(2)
  int itemCount;

  @HiveField(3)
  double grandTotal;

  @HiveField(4)
  int? customerId;

  @HiveField(5)
  String? customerName;

  @HiveField(6)
  String? createdAt;

  @HiveField(7)
  String itemsJson;

  @HiveField(8)
  int? orderIndex;

  @HiveField(9, defaultValue: 'flat')
  String discountType;

  @HiveField(10, defaultValue: 0.0)
  double discountAmount;

  @HiveField(11, defaultValue: 0.0)
  double taxAmount;

  @HiveField(12, defaultValue: 0)
  int loyaltyPointsRedeemed;

  @HiveField(13)
  String? notes;

  @HiveField(14, defaultValue: 0.0)
  double shippingAmount;

  PosHeldSaleEntity({
    this.id,
    this.referenceNo,
    this.itemCount = 0,
    this.grandTotal = 0,
    this.customerId,
    this.customerName,
    this.createdAt,
    this.itemsJson = '[]',
    this.orderIndex,
    this.discountType = 'flat',
    this.discountAmount = 0,
    this.taxAmount = 0,
    this.loyaltyPointsRedeemed = 0,
    this.notes,
    this.shippingAmount = 0,
  });

  List<PosCartItem> get items {
    try {
      return (jsonDecode(itemsJson) as List)
          .map((j) => PosCartItem.fromApiJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  factory PosHeldSaleEntity.fromListJson(Map<String, dynamic> json) {
    final customer = json['customer'] as Map<String, dynamic>?;
    final rawItems = json['items'] as List?;
    return PosHeldSaleEntity(
      id: json['id'],
      referenceNo:
          json['reference_no'] ?? json['sale_number'] ?? json['reference'],
      itemCount:
          rawItems?.length ?? (json['items_count'] as num?)?.toInt() ?? 0,
      grandTotal: (json['grand_total'] as num?)?.toDouble() ?? 0,
      customerId: customer?['id'] ?? json['customer_id'],
      customerName: customer?['name'] ?? json['customer_name'],
      createdAt: json['created_at'] ?? json['held_at'],
      itemsJson: rawItems != null ? jsonEncode(rawItems) : '[]',
      discountType: json['discount_type'] ?? 'flat',
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0,
      loyaltyPointsRedeemed:
          (json['loyalty_points_redeemed'] as num?)?.toInt() ?? 0,
      notes: json['notes'],
      shippingAmount: (json['shipping_amount'] as num?)?.toDouble() ?? 0,
    );
  }

  factory PosHeldSaleEntity.fromDetailJson(Map<String, dynamic> json) =>
      PosHeldSaleEntity.fromListJson(json);
}
