// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PosProductEntityAdapter extends TypeAdapter<PosProductEntity> {
  @override
  final int typeId = 53;

  @override
  PosProductEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PosProductEntity(
      id: fields[0] as int?,
      name: fields[1] as String?,
      sku: fields[2] as String?,
      barcode: fields[3] as String?,
      categoryId: fields[4] as int?,
      brandId: fields[5] as int?,
      retailPrice: fields[6] as double?,
      wholesalePrice: fields[7] as double?,
      vipPrice: fields[8] as double?,
      taxRate: fields[9] as double?,
      taxType: fields[10] as String?,
      unit: fields[11] as String?,
      image: fields[12] as String?,
      stock: fields[13] as int?,
      outOfStock: fields[14] as bool,
      branchStocksJson: fields[15] as String,
      orderIndex: fields[16] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, PosProductEntity obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.sku)
      ..writeByte(3)
      ..write(obj.barcode)
      ..writeByte(4)
      ..write(obj.categoryId)
      ..writeByte(5)
      ..write(obj.brandId)
      ..writeByte(6)
      ..write(obj.retailPrice)
      ..writeByte(7)
      ..write(obj.wholesalePrice)
      ..writeByte(8)
      ..write(obj.vipPrice)
      ..writeByte(9)
      ..write(obj.taxRate)
      ..writeByte(10)
      ..write(obj.taxType)
      ..writeByte(11)
      ..write(obj.unit)
      ..writeByte(12)
      ..write(obj.image)
      ..writeByte(13)
      ..write(obj.stock)
      ..writeByte(14)
      ..write(obj.outOfStock)
      ..writeByte(15)
      ..write(obj.branchStocksJson)
      ..writeByte(16)
      ..write(obj.orderIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PosProductEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PosSaleEntityAdapter extends TypeAdapter<PosSaleEntity> {
  @override
  final int typeId = 54;

  @override
  PosSaleEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PosSaleEntity(
      localRef: fields[0] as String,
      id: fields[1] as int?,
      action: fields[2] as String,
      customerId: fields[3] as int?,
      customerName: fields[4] as String?,
      discountType: fields[5] as String,
      discountAmount: fields[6] as double,
      taxAmount: fields[7] as double,
      loyaltyPointsRedeemed: fields[8] as int,
      notes: fields[9] as String?,
      heldSaleId: fields[10] as int?,
      itemsJson: fields[11] as String,
      paymentsJson: fields[12] as String,
      grandTotal: fields[13] as double,
      isSynced: fields[14] as bool,
      syncStatus: fields[15] as String,
      orderIndex: fields[16] as int?,
      createdAt: fields[17] as String?,
      shippingAmount: fields[18] == null ? 0.0 : fields[18] as double,
    );
  }

  @override
  void write(BinaryWriter writer, PosSaleEntity obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.localRef)
      ..writeByte(1)
      ..write(obj.id)
      ..writeByte(2)
      ..write(obj.action)
      ..writeByte(3)
      ..write(obj.customerId)
      ..writeByte(4)
      ..write(obj.customerName)
      ..writeByte(5)
      ..write(obj.discountType)
      ..writeByte(6)
      ..write(obj.discountAmount)
      ..writeByte(7)
      ..write(obj.taxAmount)
      ..writeByte(8)
      ..write(obj.loyaltyPointsRedeemed)
      ..writeByte(9)
      ..write(obj.notes)
      ..writeByte(10)
      ..write(obj.heldSaleId)
      ..writeByte(11)
      ..write(obj.itemsJson)
      ..writeByte(12)
      ..write(obj.paymentsJson)
      ..writeByte(13)
      ..write(obj.grandTotal)
      ..writeByte(14)
      ..write(obj.isSynced)
      ..writeByte(15)
      ..write(obj.syncStatus)
      ..writeByte(16)
      ..write(obj.orderIndex)
      ..writeByte(17)
      ..write(obj.createdAt)
      ..writeByte(18)
      ..write(obj.shippingAmount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PosSaleEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PosHeldSaleEntityAdapter extends TypeAdapter<PosHeldSaleEntity> {
  @override
  final int typeId = 55;

  @override
  PosHeldSaleEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PosHeldSaleEntity(
      id: fields[0] as int?,
      referenceNo: fields[1] as String?,
      itemCount: fields[2] as int,
      grandTotal: fields[3] as double,
      customerId: fields[4] as int?,
      customerName: fields[5] as String?,
      createdAt: fields[6] as String?,
      itemsJson: fields[7] as String,
      orderIndex: fields[8] as int?,
      discountType: fields[9] == null ? 'flat' : fields[9] as String,
      discountAmount: fields[10] == null ? 0.0 : fields[10] as double,
      taxAmount: fields[11] == null ? 0.0 : fields[11] as double,
      loyaltyPointsRedeemed: fields[12] == null ? 0 : fields[12] as int,
      notes: fields[13] as String?,
      shippingAmount: fields[14] == null ? 0.0 : fields[14] as double,
    );
  }

  @override
  void write(BinaryWriter writer, PosHeldSaleEntity obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.referenceNo)
      ..writeByte(2)
      ..write(obj.itemCount)
      ..writeByte(3)
      ..write(obj.grandTotal)
      ..writeByte(4)
      ..write(obj.customerId)
      ..writeByte(5)
      ..write(obj.customerName)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.itemsJson)
      ..writeByte(8)
      ..write(obj.orderIndex)
      ..writeByte(9)
      ..write(obj.discountType)
      ..writeByte(10)
      ..write(obj.discountAmount)
      ..writeByte(11)
      ..write(obj.taxAmount)
      ..writeByte(12)
      ..write(obj.loyaltyPointsRedeemed)
      ..writeByte(13)
      ..write(obj.notes)
      ..writeByte(14)
      ..write(obj.shippingAmount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PosHeldSaleEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
