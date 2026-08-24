import 'package:hive/hive.dart';

part 'product_model.g.dart';

@HiveType(typeId: 45)
class ProductEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? sku;

  @HiveField(3)
  String? barcode;

  @HiveField(4)
  String? description;

  @HiveField(5)
  int? categoryId;

  @HiveField(6)
  String? categoryName;

  @HiveField(7)
  int? brandId;

  @HiveField(8)
  String? brandName;

  @HiveField(9)
  int? unitId;

  @HiveField(10)
  String? unitName;

  @HiveField(11)
  String? unitShortName;

  @HiveField(12)
  double? retailPrice;

  @HiveField(13)
  double? wholesalePrice;

  @HiveField(14)
  double? vipPrice;

  @HiveField(15)
  double? costPrice;

  @HiveField(16)
  double? taxRate;

  @HiveField(17)
  String? taxType;

  @HiveField(18)
  int? currentStock;

  @HiveField(19)
  int? minStockLevel;

  @HiveField(20)
  int? openingStock;

  @HiveField(21)
  double? openingValue;

  @HiveField(22)
  String status;

  @HiveField(23)
  String? image;

  @HiveField(24)
  bool isSynced;

  @HiveField(25)
  String syncStatus;

  @HiveField(26)
  int? orderIndex;

  ProductEntity({
    this.id,
    this.name,
    this.sku,
    this.barcode,
    this.description,
    this.categoryId,
    this.categoryName,
    this.brandId,
    this.brandName,
    this.unitId,
    this.unitName,
    this.unitShortName,
    this.retailPrice,
    this.wholesalePrice,
    this.vipPrice,
    this.costPrice,
    this.taxRate,
    this.taxType,
    this.currentStock,
    this.minStockLevel,
    this.openingStock,
    this.openingValue,
    this.status = 'active',
    this.image,
    this.isSynced = true,
    this.syncStatus = 'synced',
    this.orderIndex,
  });

  bool get isOutOfStock => (currentStock ?? 0) <= 0;
  bool get isNegativeStock => (currentStock ?? 0) < 0;
  bool get isLowStock =>
      !isOutOfStock &&
      (minStockLevel ?? 0) > 0 &&
      (currentStock ?? 0) <= (minStockLevel ?? 0);

  double? get margin {
    if (retailPrice == null || costPrice == null) return null;
    return retailPrice! - costPrice!;
  }

  double? get marginPercent {
    final m = margin;
    if (m == null || retailPrice == null || retailPrice == 0) return null;
    return (m / retailPrice!) * 100;
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        if (categoryId != null) 'category_id': categoryId,
        if (unitId != null) 'unit_id': unitId,
        if (brandId != null) 'brand_id': brandId,
        if (sku != null && sku!.isNotEmpty) 'sku': sku,
        if (barcode != null && barcode!.isNotEmpty) 'barcode': barcode,
        if (costPrice != null) 'cost_price': costPrice,
        if (retailPrice != null) 'retail_price': retailPrice,
        if (wholesalePrice != null) 'wholesale_price': wholesalePrice,
        if (vipPrice != null) 'vip_price': vipPrice,
        'tax_rate': taxRate ?? 0,
        'tax_type': taxType ?? 'inclusive',
        if (minStockLevel != null) 'min_stock_level': minStockLevel,
        'opening_stock': openingStock ?? 0,
        if (openingValue != null) 'opening_stock_value': openingValue,
        if (description != null && description!.isNotEmpty)
          'description': description,
        'status': status,
      };

  factory ProductEntity.fromJson(Map<String, dynamic> json) {
    final cat = json['category'] as Map<String, dynamic>?;
    final brand = json['brand'] as Map<String, dynamic>?;
    final unit = json['unit'] as Map<String, dynamic>?;
    return ProductEntity(
      id: json['id'],
      name: json['name'],
      sku: json['sku'],
      barcode: json['barcode'],
      description: json['description'],
      categoryId: cat?['id'],
      categoryName: cat?['name'],
      brandId: brand?['id'],
      brandName: brand?['name'],
      unitId: unit?['id'],
      unitName: unit?['name'],
      unitShortName: unit?['short_name'],
      retailPrice: (json['retail_price'] as num?)?.toDouble(),
      wholesalePrice: (json['wholesale_price'] as num?)?.toDouble(),
      vipPrice: (json['vip_price'] as num?)?.toDouble(),
      costPrice: (json['cost_price'] as num?)?.toDouble(),
      taxRate: (json['tax_rate'] as num?)?.toDouble(),
      taxType: json['tax_type'],
      currentStock: json['current_stock'],
      minStockLevel: json['min_stock_level'],
      openingStock: json['opening_stock'],
      openingValue: (json['opening_stock_value'] as num?)?.toDouble(),
      status: json['status'] ?? 'active',
      image: json['image'],
      isSynced: true,
      syncStatus: 'synced',
    );
  }
}
