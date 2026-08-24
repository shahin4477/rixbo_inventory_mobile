// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'password_change_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PasswordChangeEntityAdapter extends TypeAdapter<PasswordChangeEntity> {
  @override
  final int typeId = 46;

  @override
  PasswordChangeEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PasswordChangeEntity(
      currentPassword: fields[0] as String,
      newPassword: fields[1] as String,
      passwordConfirmation: fields[2] as String,
      isSynced: fields[3] as bool,
      syncStatus: fields[4] as String,
      failureReason: fields[5] as String?,
      createdAt: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, PasswordChangeEntity obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.currentPassword)
      ..writeByte(1)
      ..write(obj.newPassword)
      ..writeByte(2)
      ..write(obj.passwordConfirmation)
      ..writeByte(3)
      ..write(obj.isSynced)
      ..writeByte(4)
      ..write(obj.syncStatus)
      ..writeByte(5)
      ..write(obj.failureReason)
      ..writeByte(6)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PasswordChangeEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
