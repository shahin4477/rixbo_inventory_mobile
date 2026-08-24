import 'package:hive/hive.dart';

part 'category_model.g.dart';

@HiveType(typeId: 42)
class CategoryEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  int? parentId;

  @HiveField(3)
  String? parentName;

  @HiveField(4)
  String? description;

  @HiveField(5)
  bool isSynced;

  @HiveField(6)
  String syncStatus;

  @HiveField(7)
  int? orderIndex;

  CategoryEntity({
    this.id,
    this.name,
    this.parentId,
    this.parentName,
    this.description,
    this.isSynced = true,
    this.syncStatus = 'synced',
    this.orderIndex,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    if (parentId != null) 'parent_id': parentId,
    if (parentName != null) 'parent_name': parentName,
    if (description != null && description!.isNotEmpty) 'description': description,
  };

  factory CategoryEntity.fromJson(Map<String, dynamic> json) {
    return CategoryEntity(
      id: json['id'],
      name: json['name'],
      parentId: json['parent_id'],
      parentName: json['parent_name'],   
      description: json['description'],
      isSynced: true,
      syncStatus: 'synced',
    );
  }
}
