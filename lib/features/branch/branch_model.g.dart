// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BranchEntityAdapter extends TypeAdapter<BranchEntity> {
  @override
  final int typeId = 47;

  @override
  BranchEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BranchEntity(
      id: fields[0] as int?,
      name: fields[1] as String?,
      code: fields[2] as String?,
      phone: fields[3] as String?,
      email: fields[4] as String?,
      address: fields[5] as String?,
      city: fields[6] as String?,
      area: fields[7] as String?,
      isWarehouse: fields[8] as bool,
      status: fields[9] as String,
      isSynced: fields[10] as bool,
      syncStatus: fields[11] as String,
      orderIndex: fields[12] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, BranchEntity obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.code)
      ..writeByte(3)
      ..write(obj.phone)
      ..writeByte(4)
      ..write(obj.email)
      ..writeByte(5)
      ..write(obj.address)
      ..writeByte(6)
      ..write(obj.city)
      ..writeByte(7)
      ..write(obj.area)
      ..writeByte(8)
      ..write(obj.isWarehouse)
      ..writeByte(9)
      ..write(obj.status)
      ..writeByte(10)
      ..write(obj.isSynced)
      ..writeByte(11)
      ..write(obj.syncStatus)
      ..writeByte(12)
      ..write(obj.orderIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BranchEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
