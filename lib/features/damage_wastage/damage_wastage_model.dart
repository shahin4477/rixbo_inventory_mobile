import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

part 'damage_wastage_model.g.dart';

@HiveType(typeId: 51)
class DamageWastageEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? referenceNo;

  @HiveField(2)
  String? damageDate;

  @HiveField(3)
  String? reason;

  @HiveField(4)
  String? status;

  @HiveField(5)
  String? notes;

  @HiveField(6)
  double? totalAmount;

  @HiveField(7)
  String? createdBy;

  @HiveField(8)
  String? approvedBy;

  @HiveField(9)
  String? approvedAt;

  @HiveField(10)
  int? orderIndex;

  DamageWastageEntity({
    this.id,
    this.referenceNo,
    this.damageDate,
    this.reason,
    this.status,
    this.notes,
    this.totalAmount,
    this.createdBy,
    this.approvedBy,
    this.approvedAt,
    this.orderIndex,
  });

  factory DamageWastageEntity.fromJson(Map<String, dynamic> json) {
    return DamageWastageEntity(
      id: json['id'] as int?,
      referenceNo: json['reference_no'] as String?,
      damageDate: json['damage_date'] as String?,
      reason: json['reason_code'] as String?,
      status: json['status'] as String?,
      notes: json['notes'] as String?,
      totalAmount: (json['total_amount'] as num?)?.toDouble(),
      createdBy: _nameFrom(json['created_by']),
      approvedBy: _nameFrom(json['approver'] ?? json['approved_by']),
      approvedAt: json['approved_at'] as String?,
    );
  }

  static String? _nameFrom(dynamic val) {
    if (val is Map) return val['name'] as String?;
    if (val is String) return val;
    return null;
  }

  bool get isDraft => status == 'draft';
  bool get isPending => status == 'pending_approval';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  String get statusLabel {
    switch (status) {
      case 'draft':
        return 'Draft';
      case 'pending_approval':
        return 'Pending Approval';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return status ?? '—';
    }
  }

  String get reasonLabel {
    switch (reason) {
      case 'expired':
        return 'Expired';
      case 'broken':
        return 'Broken';
      case 'theft':
        return 'Theft';
      case 'transit_damage':
        return 'Transit Damage';
      case 'quality_reject':
        return 'Quality Reject';
      case 'other':
        return 'Other';
      default:
        return reason ?? '—';
    }
  }

  String get formattedDate {
    if (damageDate == null) return '—';
    try {
      final dt = DateTime.parse(damageDate!);
      const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return damageDate!;
    }
  }

  String get formattedTotalAmount {
    return NumberFormat('#,##0.00').format(totalAmount ?? 0);
  }

  String? get formattedApprovedAt {
    if (approvedAt == null) return null;
    try {
      final dt = DateTime.parse(approvedAt!).toLocal();
      const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      final h = dt.hour.toString().padLeft(2, '0');
      final min = dt.minute.toString().padLeft(2, '0');
      return '${dt.day} ${m[dt.month - 1]} ${dt.year} $h:$min';
    } catch (_) {
      return approvedAt;
    }
  }
}

// ─── Detail item (API only, not stored in Hive) ───────────────────────────────

class DwDetailItem {
  final int productId;
  final String productName;
  final String? sku;
  final int quantity;
  final double unitCost;

  DwDetailItem({
    required this.productId,
    required this.productName,
    this.sku,
    required this.quantity,
    required this.unitCost,
  });

  double get total => quantity * unitCost;

  factory DwDetailItem.fromJson(Map<String, dynamic> json) {
    final product = json['product'] as Map<String, dynamic>?;
    return DwDetailItem(
      productId: (product?['id'] as int?) ?? (json['product_id'] as int?) ?? 0,
      productName: product?['name'] as String? ?? '—',
      sku: product?['sku'] as String?,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitCost: (json['unit_cost'] as num?)?.toDouble() ?? 0,
    );
  }

  String get formattedTotal => NumberFormat('#,##0.00').format(total);
  String get formattedUnitCost => NumberFormat('#,##0.00').format(unitCost);
}
