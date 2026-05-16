// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserAdapter extends TypeAdapter<User> {
  @override
  final int typeId = 19;

  @override
  User read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return User(
      (fields[23] as List).cast<UserWorkObject>(),
      id: fields[0] as int,
      firstName: fields[1] as String?,
      fkLiveInId: fields[26] as int?,
      lastName: fields[3] as String?,
      fullName: fields[2] as String?,
      userName: fields[4] as String?,
      aboutMe: fields[5] as String?,
      email: fields[6] as String?,
      mobile: fields[8] as String?,
      isPhoneVerified: fields[9] as bool?,
      userInfoAdded: fields[10] as bool?,
      userInterestAdded: fields[11] as bool?,
      gender: fields[7] as Gender?,
      createdAt: fields[12] as int?,
      updatedAt: fields[13] as dynamic,
      isOnline: fields[16] as bool?,
      interests: (fields[19] as List?)?.cast<InterestModel>(),
      livesIn: fields[24] as UserPlace?,
      fcmToken: fields[17] as String?,
      imageUrl: fields[15] as String?,
      isSocialAuth: fields[18] as bool?,
      posts: (fields[20] as List?)?.cast<PostModel>(),
      timeAgo: fields[14] as dynamic,
      chatId: fields[25] as int?,
      message: fields[27] as String?,
      homeTowns: (fields[21] as List?)?.cast<UserPlace>(),
      schools: (fields[22] as List?)?.cast<UserSchoolObject>(),
      dateOfBirth: fields[28] as String?,
      relation: fields[29] as FriendsRelation,
      isbestFriend: fields[31] as String?,
      isFriend: fields[32] as bool?,
      isFriendOfFriend: fields[33] as bool?,
      listOfMutualFriends: (fields[30] as List).cast<MutualFriendModel>(),
    );
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer
      ..writeByte(34)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.firstName)
      ..writeByte(2)
      ..write(obj.fullName)
      ..writeByte(3)
      ..write(obj.lastName)
      ..writeByte(4)
      ..write(obj.userName)
      ..writeByte(5)
      ..write(obj.aboutMe)
      ..writeByte(6)
      ..write(obj.email)
      ..writeByte(7)
      ..write(obj.gender)
      ..writeByte(8)
      ..write(obj.mobile)
      ..writeByte(9)
      ..write(obj.isPhoneVerified)
      ..writeByte(10)
      ..write(obj.userInfoAdded)
      ..writeByte(11)
      ..write(obj.userInterestAdded)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.updatedAt)
      ..writeByte(14)
      ..write(obj.timeAgo)
      ..writeByte(15)
      ..write(obj.imageUrl)
      ..writeByte(16)
      ..write(obj.isOnline)
      ..writeByte(17)
      ..write(obj.fcmToken)
      ..writeByte(18)
      ..write(obj.isSocialAuth)
      ..writeByte(19)
      ..write(obj.interests)
      ..writeByte(20)
      ..write(obj.posts)
      ..writeByte(21)
      ..write(obj.homeTowns)
      ..writeByte(22)
      ..write(obj.schools)
      ..writeByte(23)
      ..write(obj.works)
      ..writeByte(24)
      ..write(obj.livesIn)
      ..writeByte(25)
      ..write(obj.chatId)
      ..writeByte(26)
      ..write(obj.fkLiveInId)
      ..writeByte(27)
      ..write(obj.message)
      ..writeByte(28)
      ..write(obj.dateOfBirth)
      ..writeByte(29)
      ..write(obj.relation)
      ..writeByte(30)
      ..write(obj.listOfMutualFriends)
      ..writeByte(31)
      ..write(obj.isbestFriend)
      ..writeByte(32)
      ..write(obj.isFriend)
      ..writeByte(33)
      ..write(obj.isFriendOfFriend);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
