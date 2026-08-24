// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PurchaseHiveEntityAdapter extends TypeAdapter<PurchaseHiveEntity> {
  @override
  final int typeId = 49;

  @override
  PurchaseHiveEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PurchaseHiveEntity(
      id: fields[0] as int?,
      referenceNo: fields[1] as String?,
      supplierId: fields[2] as int?,
      supplierName: fields[3] as String?,
      companyName: fields[4] as String?,
      status: fields[5] as String,
      paymentStatus: fields[6] as String,
      total: fields[7] as double,
      paid: fields[8] as double,
      overallDiscount: fields[9] as double,
      tax: fields[10] as double,
      shipping: fields[11] as double,
      purchaseDate: fields[12] as String?,
      expectedDelivery: fields[13] as String?,
      orderedAt: fields[14] as String?,
      receivedAt: fields[15] as String?,
      notes: fields[16] as String?,
      itemsJson: fields[17] as String,
      paymentsJson: fields[18] as String,
      isSynced: fields[19] as bool,
      syncStatus: fields[20] as String,
      orderIndex: fields[21] as int?,
      creationAction: fields[22] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PurchaseHiveEntity obj) {
    writer
      ..writeByte(23)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.referenceNo)
      ..writeByte(2)
      ..write(obj.supplierId)
      ..writeByte(3)
      ..write(obj.supplierName)
      ..writeByte(4)
      ..write(obj.companyName)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.paymentStatus)
      ..writeByte(7)
      ..write(obj.total)
      ..writeByte(8)
      ..write(obj.paid)
      ..writeByte(9)
      ..write(obj.overallDiscount)
      ..writeByte(10)
      ..write(obj.tax)
      ..writeByte(11)
      ..write(obj.shipping)
      ..writeByte(12)
      ..write(obj.purchaseDate)
      ..writeByte(13)
      ..write(obj.expectedDelivery)
      ..writeByte(14)
      ..write(obj.orderedAt)
      ..writeByte(15)
      ..write(obj.receivedAt)
      ..writeByte(16)
      ..write(obj.notes)
      ..writeByte(17)
      ..write(obj.itemsJson)
      ..writeByte(18)
      ..write(obj.paymentsJson)
      ..writeByte(19)
      ..write(obj.isSynced)
      ..writeByte(20)
      ..write(obj.syncStatus)
      ..writeByte(21)
      ..write(obj.orderIndex)
      ..writeByte(22)
      ..write(obj.creationAction);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PurchaseHiveEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
