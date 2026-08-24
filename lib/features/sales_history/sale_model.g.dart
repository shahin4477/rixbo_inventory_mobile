// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SaleHiveEntityAdapter extends TypeAdapter<SaleHiveEntity> {
  @override
  final int typeId = 52;

  @override
  SaleHiveEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SaleHiveEntity(
      id: fields[0] as int?,
      referenceNo: fields[1] as String?,
      saleDate: fields[2] as String?,
      customerName: fields[3] as String?,
      cashierName: fields[4] as String?,
      branchName: fields[5] as String?,
      subtotal: fields[6] as double,
      discountAmount: fields[7] as double,
      taxAmount: fields[8] as double,
      grandTotal: fields[9] as double,
      paidAmount: fields[10] as double,
      paymentStatus: fields[11] as String,
      status: fields[12] as String,
      itemsJson: fields[13] as String,
      paymentsJson: fields[14] as String,
      orderIndex: fields[15] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, SaleHiveEntity obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.referenceNo)
      ..writeByte(2)
      ..write(obj.saleDate)
      ..writeByte(3)
      ..write(obj.customerName)
      ..writeByte(4)
      ..write(obj.cashierName)
      ..writeByte(5)
      ..write(obj.branchName)
      ..writeByte(6)
      ..write(obj.subtotal)
      ..writeByte(7)
      ..write(obj.discountAmount)
      ..writeByte(8)
      ..write(obj.taxAmount)
      ..writeByte(9)
      ..write(obj.grandTotal)
      ..writeByte(10)
      ..write(obj.paidAmount)
      ..writeByte(11)
      ..write(obj.paymentStatus)
      ..writeByte(12)
      ..write(obj.status)
      ..writeByte(13)
      ..write(obj.itemsJson)
      ..writeByte(14)
      ..write(obj.paymentsJson)
      ..writeByte(15)
      ..write(obj.orderIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaleHiveEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
