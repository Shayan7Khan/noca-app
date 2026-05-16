// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mutual_friend_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MutualFriendModelAdapter extends TypeAdapter<MutualFriendModel> {
  @override
  final int typeId = 9;

  @override
  MutualFriendModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MutualFriendModel(
      id: fields[0] as int?,
      fkSourceId: fields[1] as int?,
      fkTargetId: fields[2] as int?,
      isBestFriend: fields[3] as bool?,
      createdAt: fields[4] as int?,
      updatedAt: fields[5] as int?,
      deletedAt: fields[6] as int?,
      source: fields[8] as FriendsTargetModel,
      target: fields[7] as FriendsTargetModel,
    );
  }

  @override
  void write(BinaryWriter writer, MutualFriendModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fkSourceId)
      ..writeByte(2)
      ..write(obj.fkTargetId)
      ..writeByte(3)
      ..write(obj.isBestFriend)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.updatedAt)
      ..writeByte(6)
      ..write(obj.deletedAt)
      ..writeByte(7)
      ..write(obj.target)
      ..writeByte(8)
      ..write(obj.source);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MutualFriendModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
