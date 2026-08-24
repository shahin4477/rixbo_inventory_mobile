import 'dart:convert';

import 'package:hive/hive.dart';

part 'sale_model.g.dart';

enum SaleStatus { completed, voided, cancelled, draft }

extension SaleStatusX on SaleStatus {
  String get label {
    switch (this) {
      case SaleStatus.completed:
        return 'Completed';
      case SaleStatus.voided:
        return 'Voided';
      case SaleStatus.cancelled:
        return 'Cancelled';
      case SaleStatus.draft:
        return 'Draft';
    }
  }
}

enum SalePaymentStatus { unpaid, partial, paid }

extension SalePaymentStatusX on SalePaymentStatus {
  String get label {
    switch (this) {
      case SalePaymentStatus.unpaid:
        return 'Unpaid';
      case SalePaymentStatus.partial:
        return 'Partial';
      case SalePaymentStatus.paid:
        return 'Paid';
    }
  }
}

class SaleEntity {
  final int? id;
  final String? referenceNo;
  final String? saleDate;
  final String? customerName;
  final String? cashierName;
  final String? branchName;
  final double subtotal;
  final double discountAmount;
  final double taxAmount;
  final double grandTotal;
  final double paidAmount;
  final SalePaymentStatus paymentStatus;
  final SaleStatus status;
  final List<SaleItemEntity> items;
  final List<SalePaymentEntity> payments;

  const SaleEntity({
    this.id,
    this.referenceNo,
    this.saleDate,
    this.customerName,
    this.cashierName,
    this.branchName,
    this.subtotal = 0,
    this.discountAmount = 0,
    this.taxAmount = 0,
    this.grandTotal = 0,
    this.paidAmount = 0,
    this.paymentStatus = SalePaymentStatus.paid,
    this.status = SaleStatus.completed,
    this.items = const [],
    this.payments = const [],
  });

  factory SaleEntity.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] as Map<String, dynamic>?;
    final cashier = json['cashier'] as Map<String, dynamic>?;
    final branch = json['branch'] as Map<String, dynamic>?;
    final rawItems = json['items'] as List?;
    final rawPayments = json['payments'] as List?;
    return SaleEntity(
      id: json['id'],
      referenceNo: json['reference_no'],
      saleDate: _fmtDate(json['sale_date']),
      customerName: customer?['name'],
      cashierName: cashier?['name'],
      branchName: branch?['name'],
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0,
      grandTotal: (json['grand_total'] as num?)?.toDouble() ?? 0,
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0,
      paymentStatus: _parsePaymentStatus(json['payment_status']),
      status: _parseStatus(json['status']),
      items: rawItems != null
          ? rawItems
              .map((j) => SaleItemEntity.fromJson(j as Map<String, dynamic>))
              .toList()
          : const [],
      payments: rawPayments != null
          ? rawPayments
              .map(
                  (j) => SalePaymentEntity.fromJson(j as Map<String, dynamic>))
              .toList()
          : const [],
    );
  }

  static String? _fmtDate(String? s) {
    if (s == null) return null;
    try {
      final parts = s.split('T')[0].split('-');
      if (parts.length != 3) return s;
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      final month = int.tryParse(parts[1]) ?? 0;
      return '${int.parse(parts[2])} ${months[month]} ${parts[0]}';
    } catch (_) {
      return s;
    }
  }

  static SalePaymentStatus _parsePaymentStatus(String? s) {
    switch (s) {
      case 'unpaid':
        return SalePaymentStatus.unpaid;
      case 'partial':
        return SalePaymentStatus.partial;
      default:
        return SalePaymentStatus.paid;
    }
  }

  static SaleStatus _parseStatus(String? s) {
    switch (s) {
      case 'voided':
        return SaleStatus.voided;
      case 'cancelled':
        return SaleStatus.cancelled;
      case 'draft':
        return SaleStatus.draft;
      default:
        return SaleStatus.completed;
    }
  }
}

class SaleItemEntity {
  final int? id;
  final String? productName;
  final String? sku;
  final int quantity;
  final double unitPrice;
  final double discountAmount;
  final double taxAmount;
  final double lineTotal;

  const SaleItemEntity({
    this.id,
    this.productName,
    this.sku,
    this.quantity = 0,
    this.unitPrice = 0,
    this.discountAmount = 0,
    this.taxAmount = 0,
    this.lineTotal = 0,
  });

  factory SaleItemEntity.fromJson(Map<String, dynamic> json) {
    return SaleItemEntity(
      id: json['id'],
      productName: json['product_name'],
      sku: json['product_sku'],
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0,
      lineTotal: (json['line_total'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toHiveJson() => {
        'id': id,
        'product_name': productName,
        'product_sku': sku,
        'quantity': quantity,
        'unit_price': unitPrice,
        'discount_amount': discountAmount,
        'tax_amount': taxAmount,
        'line_total': lineTotal,
      };
}

class SalePaymentEntity {
  final int? id;
  final String? method;
  final String? methodLabel;
  final double amount;
  final String? referenceNo;

  const SalePaymentEntity({
    this.id,
    this.method,
    this.methodLabel,
    this.amount = 0,
    this.referenceNo,
  });

  factory SalePaymentEntity.fromJson(Map<String, dynamic> json) {
    return SalePaymentEntity(
      id: json['id'],
      method: json['payment_method'],
      methodLabel: json['method_label'],
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      referenceNo: json['reference_no'],
    );
  }

  Map<String, dynamic> toHiveJson() => {
        'id': id,
        'payment_method': method,
        'method_label': methodLabel,
        'amount': amount,
        'reference_no': referenceNo,
      };
}

// ─── Hive entity ──────────────────────────────────────────────────────────────

@HiveType(typeId: 52)
class SaleHiveEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? referenceNo;

  @HiveField(2)
  String? saleDate;

  @HiveField(3)
  String? customerName;

  @HiveField(4)
  String? cashierName;

  @HiveField(5)
  String? branchName;

  @HiveField(6)
  double subtotal;

  @HiveField(7)
  double discountAmount;

  @HiveField(8)
  double taxAmount;

  @HiveField(9)
  double grandTotal;

  @HiveField(10)
  double paidAmount;

  @HiveField(11)
  String paymentStatus;

  @HiveField(12)
  String status;

  @HiveField(13)
  String itemsJson;

  @HiveField(14)
  String paymentsJson;

  @HiveField(15)
  int? orderIndex;

  SaleHiveEntity({
    this.id,
    this.referenceNo,
    this.saleDate,
    this.customerName,
    this.cashierName,
    this.branchName,
    this.subtotal = 0,
    this.discountAmount = 0,
    this.taxAmount = 0,
    this.grandTotal = 0,
    this.paidAmount = 0,
    this.paymentStatus = 'paid',
    this.status = 'completed',
    this.itemsJson = '[]',
    this.paymentsJson = '[]',
    this.orderIndex,
  });

  SaleEntity toSaleEntity() {
    List<SaleItemEntity> items = [];
    List<SalePaymentEntity> payments = [];
    try {
      items = (jsonDecode(itemsJson) as List)
          .map((j) => SaleItemEntity.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {}
    try {
      payments = (jsonDecode(paymentsJson) as List)
          .map((j) => SalePaymentEntity.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {}
    return SaleEntity(
      id: id,
      referenceNo: referenceNo,
      saleDate: saleDate,
      customerName: customerName,
      cashierName: cashierName,
      branchName: branchName,
      subtotal: subtotal,
      discountAmount: discountAmount,
      taxAmount: taxAmount,
      grandTotal: grandTotal,
      paidAmount: paidAmount,
      paymentStatus: SalePaymentStatus.values.firstWhere(
        (e) => e.name == paymentStatus,
        orElse: () => SalePaymentStatus.paid,
      ),
      status: SaleStatus.values.firstWhere(
        (e) => e.name == status,
        orElse: () => SaleStatus.completed,
      ),
      items: items,
      payments: payments,
    );
  }

  static SaleHiveEntity fromSaleEntity(SaleEntity sale, {int? orderIndex}) {
    return SaleHiveEntity(
      id: sale.id,
      referenceNo: sale.referenceNo,
      saleDate: sale.saleDate,
      customerName: sale.customerName,
      cashierName: sale.cashierName,
      branchName: sale.branchName,
      subtotal: sale.subtotal,
      discountAmount: sale.discountAmount,
      taxAmount: sale.taxAmount,
      grandTotal: sale.grandTotal,
      paidAmount: sale.paidAmount,
      paymentStatus: sale.paymentStatus.name,
      status: sale.status.name,
      itemsJson: jsonEncode(sale.items.map((i) => i.toHiveJson()).toList()),
      paymentsJson:
          jsonEncode(sale.payments.map((p) => p.toHiveJson()).toList()),
      orderIndex: orderIndex,
    );
  }

  void copyFromSaleEntity(SaleEntity sale, {int? orderIndex}) {
    id = sale.id;
    referenceNo = sale.referenceNo;
    saleDate = sale.saleDate;
    customerName = sale.customerName;
    cashierName = sale.cashierName;
    branchName = sale.branchName;
    subtotal = sale.subtotal;
    discountAmount = sale.discountAmount;
    taxAmount = sale.taxAmount;
    grandTotal = sale.grandTotal;
    paidAmount = sale.paidAmount;
    paymentStatus = sale.paymentStatus.name;
    status = sale.status.name;
    itemsJson = jsonEncode(sale.items.map((i) => i.toHiveJson()).toList());
    paymentsJson =
        jsonEncode(sale.payments.map((p) => p.toHiveJson()).toList());
    if (orderIndex != null) this.orderIndex = orderIndex;
  }
}
