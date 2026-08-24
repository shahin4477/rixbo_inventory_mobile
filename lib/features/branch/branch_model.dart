import 'package:hive/hive.dart';

part 'branch_model.g.dart';

@HiveType(typeId: 47)
class BranchEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? code;

  @HiveField(3)
  String? phone;

  @HiveField(4)
  String? email;

  @HiveField(5)
  String? address;

  @HiveField(6)
  String? city;

  @HiveField(7)
  String? area;

  @HiveField(8)
  bool isWarehouse;

  @HiveField(9)
  String status;

  @HiveField(10)
  bool isSynced;

  @HiveField(11)
  String syncStatus;

  @HiveField(12)
  int? orderIndex;

  BranchEntity({
    this.id,
    this.name,
    this.code,
    this.phone,
    this.email,
    this.address,
    this.city,
    this.area,
    this.isWarehouse = false,
    this.status = 'active',
    this.isSynced = true,
    this.syncStatus = 'synced',
    this.orderIndex,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        if (code != null && code!.isNotEmpty) 'code': code,
        if (phone != null && phone!.isNotEmpty) 'phone': phone,
        if (email != null && email!.isNotEmpty) 'email': email,
        if (address != null && address!.isNotEmpty) 'address': address,
        if (city != null && city!.isNotEmpty) 'city': city,
        if (area != null && area!.isNotEmpty) 'area': area,
        'status': status,
      };

  factory BranchEntity.fromJson(Map<String, dynamic> json) {
    return BranchEntity(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      phone: json['phone'],
      email: json['email'],
      address: json['address'],
      city: json['city'],
      area: json['area'],
      isWarehouse: json['is_warehouse'] == true,
      status: json['status'] ?? 'active',
      isSynced: true,
      syncStatus: 'synced',
    );
  }
}
