import 'package:hive/hive.dart';

part 'brand_model.g.dart';

@HiveType(typeId: 44)
class BrandEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? description;

  @HiveField(3)
  bool isSynced;

  @HiveField(4)
  String syncStatus;

  @HiveField(5)
  int? orderIndex;

  BrandEntity({
    this.id,
    this.name,
    this.description,
    this.isSynced = true,
    this.syncStatus = 'synced',
    this.orderIndex,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    if (description != null && description!.isNotEmpty) 'description': description,
  };

  factory BrandEntity.fromJson(Map<String, dynamic> json) {
    return BrandEntity(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      isSynced: true,
      syncStatus: 'synced',
    );
  }
}
