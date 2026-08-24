// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BrandEntityAdapter extends TypeAdapter<BrandEntity> {
  @override
  final int typeId = 44;

  @override
  BrandEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BrandEntity(
      id: fields[0] as int?,
      name: fields[1] as String?,
      description: fields[2] as String?,
      isSynced: fields[3] as bool,
      syncStatus: fields[4] as String,
      orderIndex: fields[5] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, BrandEntity obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.isSynced)
      ..writeByte(4)
      ..write(obj.syncStatus)
      ..writeByte(5)
      ..write(obj.orderIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BrandEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
