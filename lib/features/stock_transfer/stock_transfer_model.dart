import 'package:hive/hive.dart';

part 'stock_transfer_model.g.dart';

@HiveType(typeId: 48)
class StockTransferEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? referenceNo;

  @HiveField(2)
  int? fromBranchId;

  @HiveField(3)
  String? fromBranchName;

  @HiveField(4)
  int? toBranchId;

  @HiveField(5)
  String? toBranchName;

  @HiveField(6)
  String? transferDate;

  @HiveField(7)
  String? status;

  @HiveField(8)
  String? notes;

  @HiveField(9)
  String? createdAt;

  @HiveField(10)
  int? orderIndex;

  StockTransferEntity({
    this.id,
    this.referenceNo,
    this.fromBranchId,
    this.fromBranchName,
    this.toBranchId,
    this.toBranchName,
    this.transferDate,
    this.status,
    this.notes,
    this.createdAt,
    this.orderIndex,
  });

  factory StockTransferEntity.fromJson(Map<String, dynamic> json) {
    return StockTransferEntity(
      id: json['id'] as int?,
      referenceNo: json['reference_no'] as String?,
      fromBranchId: (json['from_branch'] as Map<String, dynamic>?)?['id'] as int?,
      fromBranchName: (json['from_branch'] as Map<String, dynamic>?)?['name'] as String?,
      toBranchId: (json['to_branch'] as Map<String, dynamic>?)?['id'] as int?,
      toBranchName: (json['to_branch'] as Map<String, dynamic>?)?['name'] as String?,
      transferDate: json['transfer_date'] as String?,
      status: json['status'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}
