// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_work_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserWorkObjectAdapter extends TypeAdapter<UserWorkObject> {
  @override
  final int typeId = 15;

  @override
  UserWorkObject read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserWorkObject(
      id: fields[0] as int?,
      fkUserId: fields[1] as int,
      placeName: fields[2] as String,
      job: fields[3] as String,
      company: fields[4] as String,
      createdAt: fields[5] as dynamic,
      updatedAt: fields[6] as dynamic,
    );
  }

  @override
  void write(BinaryWriter writer, UserWorkObject obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fkUserId)
      ..writeByte(2)
      ..write(obj.placeName)
      ..writeByte(3)
      ..write(obj.job)
      ..writeByte(4)
      ..write(obj.company)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserWorkObjectAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
