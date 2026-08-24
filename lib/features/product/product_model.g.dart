// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProductEntityAdapter extends TypeAdapter<ProductEntity> {
  @override
  final int typeId = 45;

  @override
  ProductEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProductEntity(
      id: fields[0] as int?,
      name: fields[1] as String?,
      sku: fields[2] as String?,
      barcode: fields[3] as String?,
      description: fields[4] as String?,
      categoryId: fields[5] as int?,
      categoryName: fields[6] as String?,
      brandId: fields[7] as int?,
      brandName: fields[8] as String?,
      unitId: fields[9] as int?,
      unitName: fields[10] as String?,
      unitShortName: fields[11] as String?,
      retailPrice: fields[12] as double?,
      wholesalePrice: fields[13] as double?,
      vipPrice: fields[14] as double?,
      costPrice: fields[15] as double?,
      taxRate: fields[16] as double?,
      taxType: fields[17] as String?,
      currentStock: fields[18] as int?,
      minStockLevel: fields[19] as int?,
      openingStock: fields[20] as int?,
      openingValue: fields[21] as double?,
      status: fields[22] as String,
      image: fields[23] as String?,
      isSynced: fields[24] as bool,
      syncStatus: fields[25] as String,
      orderIndex: fields[26] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, ProductEntity obj) {
    writer
      ..writeByte(27)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.sku)
      ..writeByte(3)
      ..write(obj.barcode)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.categoryId)
      ..writeByte(6)
      ..write(obj.categoryName)
      ..writeByte(7)
      ..write(obj.brandId)
      ..writeByte(8)
      ..write(obj.brandName)
      ..writeByte(9)
      ..write(obj.unitId)
      ..writeByte(10)
      ..write(obj.unitName)
      ..writeByte(11)
      ..write(obj.unitShortName)
      ..writeByte(12)
      ..write(obj.retailPrice)
      ..writeByte(13)
      ..write(obj.wholesalePrice)
      ..writeByte(14)
      ..write(obj.vipPrice)
      ..writeByte(15)
      ..write(obj.costPrice)
      ..writeByte(16)
      ..write(obj.taxRate)
      ..writeByte(17)
      ..write(obj.taxType)
      ..writeByte(18)
      ..write(obj.currentStock)
      ..writeByte(19)
      ..write(obj.minStockLevel)
      ..writeByte(20)
      ..write(obj.openingStock)
      ..writeByte(21)
      ..write(obj.openingValue)
      ..writeByte(22)
      ..write(obj.status)
      ..writeByte(23)
      ..write(obj.image)
      ..writeByte(24)
      ..write(obj.isSynced)
      ..writeByte(25)
      ..write(obj.syncStatus)
      ..writeByte(26)
      ..write(obj.orderIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
