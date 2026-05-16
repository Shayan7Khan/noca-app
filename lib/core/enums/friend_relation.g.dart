// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friend_relation.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FriendsRelationAdapter extends TypeAdapter<FriendsRelation> {
  @override
  final int typeId = 21;

  @override
  FriendsRelation read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return FriendsRelation.friend;
      case 1:
        return FriendsRelation.friendOfFriend;
      case 2:
        return FriendsRelation.bestFriend;
      case 3:
        return FriendsRelation.unknown;
      default:
        return FriendsRelation.friend;
    }
  }

  @override
  void write(BinaryWriter writer, FriendsRelation obj) {
    switch (obj) {
      case FriendsRelation.friend:
        writer.writeByte(0);
        break;
      case FriendsRelation.friendOfFriend:
        writer.writeByte(1);
        break;
      case FriendsRelation.bestFriend:
        writer.writeByte(2);
        break;
      case FriendsRelation.unknown:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FriendsRelationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
