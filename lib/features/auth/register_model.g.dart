// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RegisterEntityAdapter extends TypeAdapter<RegisterEntity> {
  @override
  final int typeId = 50;

  @override
  RegisterEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RegisterEntity(
      id: fields[0] as int?,
      name: fields[1] as String?,
      email: fields[2] as String?,
      password: fields[3] as String?,
      passwordConfirmation: fields[4] as String?,
      isSynced: fields[5] as bool,
      syncStatus: fields[6] as String,
      accessToken: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, RegisterEntity obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.password)
      ..writeByte(4)
      ..write(obj.passwordConfirmation)
      ..writeByte(5)
      ..write(obj.isSynced)
      ..writeByte(6)
      ..write(obj.syncStatus)
      ..writeByte(7)
      ..write(obj.accessToken);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RegisterEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
