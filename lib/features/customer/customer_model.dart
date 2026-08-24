import 'package:hive/hive.dart';

part 'customer_model.g.dart';

@HiveType(typeId: 41)
class CustomerEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? email;

  @HiveField(3)
  String? phone;

  @HiveField(4)
  String? group;

  @HiveField(5)
  String? creditLimit;

  @HiveField(6)
  String? dueAmount;

  @HiveField(7)
  String? loyaltyPoints;

  @HiveField(8)
  String? notes;

  @HiveField(9)
  String? memberSince;

  @HiveField(10)
  bool isSynced;

  @HiveField(11)
  String syncStatus;

  @HiveField(12)
  int? orderIndex;

  CustomerEntity({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.group,
    this.creditLimit,
    this.dueAmount,
    this.loyaltyPoints,
    this.notes,
    this.memberSince,
    this.isSynced = true,
    this.syncStatus = "synced",
    this.orderIndex,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'phone': phone,
    'customer_group': group,
    'credit_limit': double.tryParse(creditLimit ?? '0') ?? 0,
    if (notes != null) 'notes': notes,
  };

  factory CustomerEntity.fromJson(Map<String, dynamic> json) {
    return CustomerEntity(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      group: json['customer_group'],
      creditLimit: json['credit_limit']?.toString(),
      dueAmount: json['due']?.toString(),
      loyaltyPoints: json['loyalty_points']?.toString(),
      notes: json['notes'],
      memberSince: json['member_since'],
      isSynced: true,
      syncStatus: json['syncStatus'] ?? "synced",
      orderIndex: json['orderIndex'],
    );
  }
}
