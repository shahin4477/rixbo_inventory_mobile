// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'damage_wastage_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DamageWastageEntityAdapter extends TypeAdapter<DamageWastageEntity> {
  @override
  final int typeId = 51;

  @override
  DamageWastageEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DamageWastageEntity(
      id: fields[0] as int?,
      referenceNo: fields[1] as String?,
      damageDate: fields[2] as String?,
      reason: fields[3] as String?,
      status: fields[4] as String?,
      notes: fields[5] as String?,
      totalAmount: fields[6] as double?,
      createdBy: fields[7] as String?,
      approvedBy: fields[8] as String?,
      approvedAt: fields[9] as String?,
      orderIndex: fields[10] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, DamageWastageEntity obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.referenceNo)
      ..writeByte(2)
      ..write(obj.damageDate)
      ..writeByte(3)
      ..write(obj.reason)
      ..writeByte(4)
      ..write(obj.status)
      ..writeByte(5)
      ..write(obj.notes)
      ..writeByte(6)
      ..write(obj.totalAmount)
      ..writeByte(7)
      ..write(obj.createdBy)
      ..writeByte(8)
      ..write(obj.approvedBy)
      ..writeByte(9)
      ..write(obj.approvedAt)
      ..writeByte(10)
      ..write(obj.orderIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DamageWastageEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
