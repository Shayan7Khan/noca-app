// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_school_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserSchoolObjectAdapter extends TypeAdapter<UserSchoolObject> {
  @override
  final int typeId = 17;

  @override
  UserSchoolObject read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserSchoolObject(
      id: fields[0] as int?,
      fkUserId: fields[1] as int,
      placeName: fields[2] as String,
      schoolName: fields[3] as String,
      degree: fields[4] as String,
      createdAt: fields[5] as dynamic,
      updatedAt: fields[6] as dynamic,
    );
  }

  @override
  void write(BinaryWriter writer, UserSchoolObject obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fkUserId)
      ..writeByte(2)
      ..write(obj.placeName)
      ..writeByte(3)
      ..write(obj.schoolName)
      ..writeByte(4)
      ..write(obj.degree)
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
      other is UserSchoolObjectAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
