// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ConversationModelAdapter extends TypeAdapter<ConversationModel> {
  @override
  final int typeId = 22;

  @override
  ConversationModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ConversationModel(
      id: fields[0] as int?,
      lastMessage: fields[1] as String?,
      lastMessagePlainText: fields[2] as String?,
      lastMessageFrom: fields[3] as int?,
      lastMessageId: fields[4] as int?,
      lastMessageStatus: fields[5] as bool?,
      isFriend: fields[6] as bool?,
      type: fields[7] as String?,
      adminId: fields[8] as int?,
      name: fields[9] as String?,
      description: fields[10] as String?,
      profilePicture: fields[11] as String?,
      createdAt: fields[12] as int?,
      updatedAt: fields[13] as int?,
      conversationUsers: (fields[14] as List?)?.cast<ConversationUserModel>(),
      timeAgo: fields[16] as dynamic,
      isBestFriend: fields[15] as bool?,
      hasMutualFriends: fields[18] as bool?,
    )..isUserTYping = fields[17] as bool;
  }

  @override
  void write(BinaryWriter writer, ConversationModel obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.lastMessage)
      ..writeByte(2)
      ..write(obj.lastMessagePlainText)
      ..writeByte(3)
      ..write(obj.lastMessageFrom)
      ..writeByte(4)
      ..write(obj.lastMessageId)
      ..writeByte(5)
      ..write(obj.lastMessageStatus)
      ..writeByte(6)
      ..write(obj.isFriend)
      ..writeByte(7)
      ..write(obj.type)
      ..writeByte(8)
      ..write(obj.adminId)
      ..writeByte(9)
      ..write(obj.name)
      ..writeByte(10)
      ..write(obj.description)
      ..writeByte(11)
      ..write(obj.profilePicture)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.updatedAt)
      ..writeByte(14)
      ..write(obj.conversationUsers)
      ..writeByte(15)
      ..write(obj.isBestFriend)
      ..writeByte(16)
      ..write(obj.timeAgo)
      ..writeByte(17)
      ..write(obj.isUserTYping)
      ..writeByte(18)
      ..write(obj.hasMutualFriends);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConversationModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ConversationUserModelAdapter extends TypeAdapter<ConversationUserModel> {
  @override
  final int typeId = 23;

  @override
  ConversationUserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ConversationUserModel(
      id: fields[0] as int?,
      fkUserId: fields[1] as int?,
      fkConversationId: fields[2] as int?,
      type: fields[3] as String?,
      createdAt: fields[4] as int?,
      updatedAt: fields[5] as int?,
      user: fields[6] as User?,
    )..isOnline = fields[7] as bool;
  }

  @override
  void write(BinaryWriter writer, ConversationUserModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fkUserId)
      ..writeByte(2)
      ..write(obj.fkConversationId)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.updatedAt)
      ..writeByte(6)
      ..write(obj.user)
      ..writeByte(7)
      ..write(obj.isOnline);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConversationUserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
