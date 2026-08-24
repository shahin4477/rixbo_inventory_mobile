import 'dart:convert';

import 'package:hive/hive.dart';

part 'purchase_model.g.dart';

enum PurchaseStatus { draft, ordered, received, completed, cancelled }

extension PurchaseStatusX on PurchaseStatus {
  String get label {
    switch (this) {
      case PurchaseStatus.draft:
        return 'Draft';
      case PurchaseStatus.ordered:
        return 'Ordered';
      case PurchaseStatus.received:
        return 'Received';
      case PurchaseStatus.completed:
        return 'Completed';
      case PurchaseStatus.cancelled:
        return 'Cancelled';
    }
  }
}

enum PaymentStatus { unpaid, partial, paid }

extension PaymentStatusX on PaymentStatus {
  String get label {
    switch (this) {
      case PaymentStatus.unpaid:
        return 'Unpaid';
      case PaymentStatus.partial:
        return 'Partial';
      case PaymentStatus.paid:
        return 'Paid';
    }
  }
}

class PurchaseOrderEntity {
  final int? id;
  final String? referenceNo;
  final String? supplierName;
  final String? companyName;
  final int? supplierId;
  final PurchaseStatus status;
  final PaymentStatus paymentStatus;
  final double total;
  final double paid;
  final double overallDiscount;
  final double tax;
  final double shipping;
  final String? purchaseDate;
  final String? expectedDelivery;
  final String? orderedAt;
  final String? receivedAt;
  final String? notes;
  final List<PurchaseItemEntity> items;
  final List<PurchasePaymentEntity> payments;

  double get due => total - paid;

  const PurchaseOrderEntity({
    this.id,
    this.referenceNo,
    this.supplierName,
    this.companyName,
    this.supplierId,
    this.status = PurchaseStatus.draft,
    this.paymentStatus = PaymentStatus.unpaid,
    this.total = 0,
    this.paid = 0,
    this.overallDiscount = 0,
    this.tax = 0,
    this.shipping = 0,
    this.purchaseDate,
    this.expectedDelivery,
    this.orderedAt,
    this.receivedAt,
    this.notes,
    this.items = const [],
    this.payments = const [],
  });

  double get subTotal => items.fold(0.0, (s, i) => s + i.lineTotal);

  factory PurchaseOrderEntity.fromJson(Map<String, dynamic> json) {
    final supplier = json['supplier'] as Map<String, dynamic>?;
    final rawItems = json['items'] as List?;
    final rawPayments = json['payments'] as List?;
    return PurchaseOrderEntity(
      id: json['id'],
      referenceNo: json['reference_no'],
      supplierId: supplier?['id'],
      supplierName: supplier?['name'],
      companyName: supplier?['company_name'],
      purchaseDate: _fmtDate(json['purchase_date']),
      expectedDelivery: _fmtDate(json['expected_delivery_date']),
      status: _parseStatus(json['status']),
      paymentStatus: _parsePaymentStatus(json['payment_status']),
      total: (json['total_amount'] as num?)?.toDouble() ?? 0,
      paid: (json['paid_amount'] as num?)?.toDouble() ?? 0,
      overallDiscount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      tax: (json['tax_amount'] as num?)?.toDouble() ?? 0,
      shipping: (json['shipping_cost'] as num?)?.toDouble() ?? 0,
      notes: json['notes'],
      orderedAt: _fmtDate(json['ordered_at']),
      receivedAt: _fmtDate(json['received_at']),
      items: rawItems != null
          ? rawItems
              .map((j) =>
                  PurchaseItemEntity.fromJson(j as Map<String, dynamic>))
              .toList()
          : const [],
      payments: rawPayments != null
          ? rawPayments
              .map((j) =>
                  PurchasePaymentEntity.fromJson(j as Map<String, dynamic>))
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson(String action) => {
        'supplier_id': supplierId,
        'purchase_date': _toApiDate(purchaseDate),
        if (expectedDelivery != null)
          'expected_delivery_date': _toApiDate(expectedDelivery),
        'items': items.map((i) => i.toJson()).toList(),
        'discount_amount': overallDiscount,
        'tax_amount': tax,
        'shipping_cost': shipping,
        if (notes != null && notes!.isNotEmpty) 'notes': notes,
        'action': action,
      };

  static String? _toApiDate(String? display) {
    if (display == null) return null;
    try {
      const months = {
        'Jan': '01', 'Feb': '02', 'Mar': '03', 'Apr': '04',
        'May': '05', 'Jun': '06', 'Jul': '07', 'Aug': '08',
        'Sep': '09', 'Oct': '10', 'Nov': '11', 'Dec': '12',
      };
      final parts = display.split(' ');
      if (parts.length != 3) return display;
      final day = parts[0].padLeft(2, '0');
      final month = months[parts[1]] ?? '01';
      final year = parts[2];
      return '$year-$month-$day';
    } catch (_) {
      return display;
    }
  }

  static String? _fmtDate(String? s) {
    if (s == null) return null;
    try {
      final parts = s.split('T')[0].split('-');
      if (parts.length != 3) return s;
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final month = int.tryParse(parts[1]) ?? 0;
      return '${int.parse(parts[2])} ${months[month]} ${parts[0]}';
    } catch (_) {
      return s;
    }
  }

  static PurchaseStatus _parseStatus(String? s) {
    switch (s) {
      case 'ordered':
        return PurchaseStatus.ordered;
      case 'received':
        return PurchaseStatus.received;
      case 'completed':
        return PurchaseStatus.completed;
      case 'cancelled':
        return PurchaseStatus.cancelled;
      default:
        return PurchaseStatus.draft;
    }
  }

  static PaymentStatus _parsePaymentStatus(String? s) {
    switch (s) {
      case 'paid':
        return PaymentStatus.paid;
      case 'partial':
        return PaymentStatus.partial;
      default:
        return PaymentStatus.unpaid;
    }
  }

  PurchaseOrderEntity copyWith({
    int? id,
    String? referenceNo,
    String? supplierName,
    String? companyName,
    int? supplierId,
    PurchaseStatus? status,
    PaymentStatus? paymentStatus,
    double? total,
    double? paid,
    double? overallDiscount,
    double? tax,
    double? shipping,
    String? purchaseDate,
    String? expectedDelivery,
    String? orderedAt,
    String? receivedAt,
    String? notes,
    List<PurchaseItemEntity>? items,
    List<PurchasePaymentEntity>? payments,
  }) =>
      PurchaseOrderEntity(
        id: id ?? this.id,
        referenceNo: referenceNo ?? this.referenceNo,
        supplierName: supplierName ?? this.supplierName,
        companyName: companyName ?? this.companyName,
        supplierId: supplierId ?? this.supplierId,
        status: status ?? this.status,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        total: total ?? this.total,
        paid: paid ?? this.paid,
        overallDiscount: overallDiscount ?? this.overallDiscount,
        tax: tax ?? this.tax,
        shipping: shipping ?? this.shipping,
        purchaseDate: purchaseDate ?? this.purchaseDate,
        expectedDelivery: expectedDelivery ?? this.expectedDelivery,
        orderedAt: orderedAt ?? this.orderedAt,
        receivedAt: receivedAt ?? this.receivedAt,
        notes: notes ?? this.notes,
        items: items ?? this.items,
        payments: payments ?? this.payments,
      );
}

class PurchaseItemEntity {
  final int? id;
  final int? productId;
  final String? productName;
  final String? sku;
  final int orderedQty;
  final int receivedQty;
  final double unitCost;
  final double discount;

  double get lineTotal => (unitCost * orderedQty) - discount;
  int get remainingQty => orderedQty - receivedQty;

  const PurchaseItemEntity({
    this.id,
    this.productId,
    this.productName,
    this.sku,
    this.orderedQty = 0,
    this.receivedQty = 0,
    this.unitCost = 0,
    this.discount = 0,
  });

  factory PurchaseItemEntity.fromJson(Map<String, dynamic> json) {
    final product = json['product'] as Map<String, dynamic>?;
    return PurchaseItemEntity(
      id: json['id'],
      productId: product?['id'],
      productName: product?['name'],
      sku: product?['sku'],
      orderedQty: (json['ordered_quantity'] as num?)?.toInt() ?? 0,
      receivedQty: (json['received_quantity'] as num?)?.toInt() ?? 0,
      unitCost: (json['unit_cost'] as num?)?.toDouble() ?? 0,
      discount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'ordered_quantity': orderedQty,
        'unit_cost': unitCost,
        'discount_amount': discount,
      };

  Map<String, dynamic> toHiveJson() => {
        'id': id,
        'product': {'id': productId, 'name': productName, 'sku': sku},
        'ordered_quantity': orderedQty,
        'received_quantity': receivedQty,
        'unit_cost': unitCost,
        'discount_amount': discount,
      };

  PurchaseItemEntity copyWith({
    int? id,
    int? productId,
    String? productName,
    String? sku,
    int? orderedQty,
    int? receivedQty,
    double? unitCost,
    double? discount,
  }) =>
      PurchaseItemEntity(
        id: id ?? this.id,
        productId: productId ?? this.productId,
        productName: productName ?? this.productName,
        sku: sku ?? this.sku,
        orderedQty: orderedQty ?? this.orderedQty,
        receivedQty: receivedQty ?? this.receivedQty,
        unitCost: unitCost ?? this.unitCost,
        discount: discount ?? this.discount,
      );
}

class PurchasePaymentEntity {
  final int? id;
  final double amount;
  final String? method;
  final String? date;
  final String? referenceNo;
  final String? notes;

  const PurchasePaymentEntity({
    this.id,
    this.amount = 0,
    this.method,
    this.date,
    this.referenceNo,
    this.notes,
  });

  factory PurchasePaymentEntity.fromJson(Map<String, dynamic> json) {
    return PurchasePaymentEntity(
      id: json['id'],
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      method: json['payment_method'],
      date: json['payment_date'],
      referenceNo: json['reference_no'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson(int purchaseId) => {
        'amount': amount,
        'payment_method': method?.toLowerCase() ?? 'cash',
        'payment_date': date,
        if (referenceNo != null) 'reference_no': referenceNo,
        if (notes != null) 'notes': notes,
      };

  Map<String, dynamic> toHiveJson() => {
        'id': id,
        'amount': amount,
        'payment_method': method,
        'payment_date': date,
        'reference_no': referenceNo,
        'notes': notes,
      };
}

// ─── Hive entity ──────────────────────────────────────────────────────────────

@HiveType(typeId: 49)
class PurchaseHiveEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? referenceNo;

  @HiveField(2)
  int? supplierId;

  @HiveField(3)
  String? supplierName;

  @HiveField(4)
  String? companyName;

  @HiveField(5)
  String status;

  @HiveField(6)
  String paymentStatus;

  @HiveField(7)
  double total;

  @HiveField(8)
  double paid;

  @HiveField(9)
  double overallDiscount;

  @HiveField(10)
  double tax;

  @HiveField(11)
  double shipping;

  @HiveField(12)
  String? purchaseDate;

  @HiveField(13)
  String? expectedDelivery;

  @HiveField(14)
  String? orderedAt;

  @HiveField(15)
  String? receivedAt;

  @HiveField(16)
  String? notes;

  @HiveField(17)
  String itemsJson;

  @HiveField(18)
  String paymentsJson;

  @HiveField(19)
  bool isSynced;

  /// 'synced' | 'created' | 'pending_ordered' | 'pending_cancelled'
  @HiveField(20)
  String syncStatus;

  @HiveField(21)
  int? orderIndex;

  /// 'draft' or 'order' — only set when syncStatus == 'created'
  @HiveField(22)
  String? creationAction;

  PurchaseHiveEntity({
    this.id,
    this.referenceNo,
    this.supplierId,
    this.supplierName,
    this.companyName,
    this.status = 'draft',
    this.paymentStatus = 'unpaid',
    this.total = 0,
    this.paid = 0,
    this.overallDiscount = 0,
    this.tax = 0,
    this.shipping = 0,
    this.purchaseDate,
    this.expectedDelivery,
    this.orderedAt,
    this.receivedAt,
    this.notes,
    this.itemsJson = '[]',
    this.paymentsJson = '[]',
    this.isSynced = true,
    this.syncStatus = 'synced',
    this.orderIndex,
    this.creationAction,
  });

  PurchaseOrderEntity toOrderEntity() {
    List<PurchaseItemEntity> items = [];
    List<PurchasePaymentEntity> payments = [];
    try {
      items = (jsonDecode(itemsJson) as List)
          .map((j) => PurchaseItemEntity.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {}
    try {
      payments = (jsonDecode(paymentsJson) as List)
          .map((j) => PurchasePaymentEntity.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {}
    return PurchaseOrderEntity(
      id: id,
      referenceNo: referenceNo,
      supplierId: supplierId,
      supplierName: supplierName,
      companyName: companyName,
      status: PurchaseStatus.values.firstWhere(
        (e) => e.name == status,
        orElse: () => PurchaseStatus.draft,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.name == paymentStatus,
        orElse: () => PaymentStatus.unpaid,
      ),
      total: total,
      paid: paid,
      overallDiscount: overallDiscount,
      tax: tax,
      shipping: shipping,
      purchaseDate: purchaseDate,
      expectedDelivery: expectedDelivery,
      orderedAt: orderedAt,
      receivedAt: receivedAt,
      notes: notes,
      items: items,
      payments: payments,
    );
  }

  static PurchaseHiveEntity fromOrderEntity(
    PurchaseOrderEntity order, {
    bool isSynced = true,
    String syncStatus = 'synced',
    int? orderIndex,
    String? creationAction,
  }) {
    return PurchaseHiveEntity(
      id: order.id,
      referenceNo: order.referenceNo,
      supplierId: order.supplierId,
      supplierName: order.supplierName,
      companyName: order.companyName,
      status: order.status.name,
      paymentStatus: order.paymentStatus.name,
      total: order.total,
      paid: order.paid,
      overallDiscount: order.overallDiscount,
      tax: order.tax,
      shipping: order.shipping,
      purchaseDate: order.purchaseDate,
      expectedDelivery: order.expectedDelivery,
      orderedAt: order.orderedAt,
      receivedAt: order.receivedAt,
      notes: order.notes,
      itemsJson: jsonEncode(order.items.map((i) => i.toHiveJson()).toList()),
      paymentsJson: jsonEncode(order.payments.map((p) => p.toHiveJson()).toList()),
      isSynced: isSynced,
      syncStatus: syncStatus,
      orderIndex: orderIndex,
      creationAction: creationAction,
    );
  }

  void copyFromOrderEntity(PurchaseOrderEntity order) {
    id = order.id;
    referenceNo = order.referenceNo;
    supplierId = order.supplierId;
    supplierName = order.supplierName;
    companyName = order.companyName;
    status = order.status.name;
    paymentStatus = order.paymentStatus.name;
    total = order.total;
    paid = order.paid;
    overallDiscount = order.overallDiscount;
    tax = order.tax;
    shipping = order.shipping;
    purchaseDate = order.purchaseDate;
    expectedDelivery = order.expectedDelivery;
    orderedAt = order.orderedAt;
    receivedAt = order.receivedAt;
    notes = order.notes;
    itemsJson = jsonEncode(order.items.map((i) => i.toHiveJson()).toList());
    paymentsJson = jsonEncode(order.payments.map((p) => p.toHiveJson()).toList());
  }
}
