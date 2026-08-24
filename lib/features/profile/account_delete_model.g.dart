// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_delete_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AccountDeleteEntityAdapter extends TypeAdapter<AccountDeleteEntity> {
  @override
  final int typeId = 57;

  @override
  AccountDeleteEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AccountDeleteEntity(
      password: fields[0] as String,
      isSynced: fields[1] as bool,
      syncStatus: fields[2] as String,
      failureReason: fields[3] as String?,
      createdAt: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, AccountDeleteEntity obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.password)
      ..writeByte(1)
      ..write(obj.isSynced)
      ..writeByte(2)
      ..write(obj.syncStatus)
      ..writeByte(3)
      ..write(obj.failureReason)
      ..writeByte(4)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AccountDeleteEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
