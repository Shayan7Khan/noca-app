import 'package:hive/hive.dart';
part 'friend_relation.g.dart';

@HiveType(typeId: 21) // Assign a unique typeId for the FriendsModelUser
enum FriendsRelation {
  @HiveField(0)
  friend,
  @HiveField(1)
  friendOfFriend,
  @HiveField(2)
  bestFriend,
  @HiveField(3)
  unknown
}
