// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DashboardCacheEntityAdapter extends TypeAdapter<DashboardCacheEntity> {
  @override
  final int typeId = 56;

  @override
  DashboardCacheEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DashboardCacheEntity(
      rawJson: fields[0] as String,
      cachedAt: fields[1] as String,
    );
  }

  @override
  void write(BinaryWriter writer, DashboardCacheEntity obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.rawJson)
      ..writeByte(1)
      ..write(obj.cachedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DashboardCacheEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
