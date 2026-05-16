// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_place_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserPlaceAdapter extends TypeAdapter<UserPlace> {
  @override
  final int typeId = 16;

  @override
  UserPlace read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserPlace(
      id: fields[0] as int?,
      fkUserId: fields[1] as int,
      placeName: fields[2] as String,
      createdAt: fields[3] as dynamic,
      updatedAt: fields[4] as dynamic,
    );
  }

  @override
  void write(BinaryWriter writer, UserPlace obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fkUserId)
      ..writeByte(2)
      ..write(obj.placeName)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserPlaceAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
