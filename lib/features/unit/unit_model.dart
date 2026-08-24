import 'package:hive/hive.dart';

part 'unit_model.g.dart';

@HiveType(typeId: 43)
class UnitEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? shortName;

  @HiveField(3)
  bool isSynced;

  @HiveField(4)
  String syncStatus;

  @HiveField(5)
  int? orderIndex;

  UnitEntity({
    this.id,
    this.name,
    this.shortName,
    this.isSynced = true,
    this.syncStatus = 'synced',
    this.orderIndex,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'short_name': shortName,
  };

  factory UnitEntity.fromJson(Map<String, dynamic> json) {
    return UnitEntity(
      id: json['id'],
      name: json['name'],
      shortName: json['short_name'],
      isSynced: true,
      syncStatus: 'synced',
    );
  }
}
