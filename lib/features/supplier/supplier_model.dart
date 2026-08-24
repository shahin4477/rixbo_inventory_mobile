import 'package:hive/hive.dart';
part 'supplier_model.g.dart';

@HiveType(typeId: 40)
class SupplierEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? companyName;

  @HiveField(3)
  String? email;

  @HiveField(4)
  String? phone;

  @HiveField(5)
  String? address;

  @HiveField(6)
  String? status;

  @HiveField(7)
  String? openingBalance;

  @HiveField(8)
  String? currentBalance;

  @HiveField(9)
  bool isSynced;

  @HiveField(10)
  String syncStatus;

  @HiveField(11)
  int? orderIndex;

  @HiveField(12)
  String? paymentTerms;

  @HiveField(13)
  String? notes;

  SupplierEntity({
    this.id,
    this.name,
    this.companyName,
    this.email,
    this.phone,
    this.address,
    this.status,
    this.openingBalance,
    this.currentBalance,
    this.isSynced = true,
    this.syncStatus = "synced",
    this.orderIndex,
    this.paymentTerms,
    this.notes,
  });
  Map<String, dynamic> toJson() => {
    'name': name,
    'company_name': companyName,
    'email': email,
    'phone': phone,
    'address': address,
    'status': status,
    'opening_balance': double.tryParse(openingBalance ?? '0') ?? 0,
    if (paymentTerms != null) 'payment_terms': paymentTerms,
    'notes': notes,
  };
  factory SupplierEntity.fromJson(Map<String, dynamic> json) {
    return SupplierEntity(
      id: json['id'],
      name: json['name'],
      companyName: json['company_name'],
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
      status: json['status'],
      openingBalance: json['opening_balance']?.toString(),
      currentBalance: json['current_balance']?.toString(),
      isSynced: true,
      syncStatus: json['syncStatus'] ?? "synced",
      orderIndex: json['orderIndex'],
      paymentTerms: json['payment_terms'],
      notes: json['notes'],
    );
  }
}
