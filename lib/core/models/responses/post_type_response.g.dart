// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_type_response.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PostTypeModelAdapter extends TypeAdapter<PostTypeModel> {
  @override
  final int typeId = 6;

  @override
  PostTypeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PostTypeModel(
      id: fields[0] as int?,
      name: fields[1] as String?,
      imageUrl: fields[2] as String?,
      createdAt: fields[3] as int?,
      updatedAt: fields[4] as int?,
    )..isSelect = fields[5] as bool;
  }

  @override
  void write(BinaryWriter writer, PostTypeModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.imageUrl)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.updatedAt)
      ..writeByte(5)
      ..write(obj.isSelect);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostTypeModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
