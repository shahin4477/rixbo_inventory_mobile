// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_transfer_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class StockTransferEntityAdapter extends TypeAdapter<StockTransferEntity> {
  @override
  final int typeId = 48;

  @override
  StockTransferEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StockTransferEntity(
      id: fields[0] as int?,
      referenceNo: fields[1] as String?,
      fromBranchId: fields[2] as int?,
      fromBranchName: fields[3] as String?,
      toBranchId: fields[4] as int?,
      toBranchName: fields[5] as String?,
      transferDate: fields[6] as String?,
      status: fields[7] as String?,
      notes: fields[8] as String?,
      createdAt: fields[9] as String?,
      orderIndex: fields[10] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, StockTransferEntity obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.referenceNo)
      ..writeByte(2)
      ..write(obj.fromBranchId)
      ..writeByte(3)
      ..write(obj.fromBranchName)
      ..writeByte(4)
      ..write(obj.toBranchId)
      ..writeByte(5)
      ..write(obj.toBranchName)
      ..writeByte(6)
      ..write(obj.transferDate)
      ..writeByte(7)
      ..write(obj.status)
      ..writeByte(8)
      ..write(obj.notes)
      ..writeByte(9)
      ..write(obj.createdAt)
      ..writeByte(10)
      ..write(obj.orderIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockTransferEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
