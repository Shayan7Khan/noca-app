import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/others/functions/find_conversation_time.dart';
part 'conversation_model.g.dart';

@HiveType(typeId: 22) // Assign a unique typeId for the FriendsModelUser
class ConversationModel {
  @HiveField(0)
  int? id;
  @HiveField(1)
  String? lastMessage;
  @HiveField(2)
  String? lastMessagePlainText;
  @HiveField(3)
  int? lastMessageFrom;
  @HiveField(4)
  int? lastMessageId;
  @HiveField(5)
  bool? lastMessageStatus;
  @HiveField(6)
  bool? isFriend;
  @HiveField(7)
  String? type;
  @HiveField(8)
  int? adminId;
  @HiveField(9)
  String? name;
  @HiveField(10)
  String? description;
  @HiveField(11)
  String? profilePicture;
  @HiveField(12)
  int? createdAt;
  @HiveField(13)
  int? updatedAt;
  @HiveField(14)
  List<ConversationUserModel>? conversationUsers;
  @HiveField(15)
  bool? isBestFriend;
  @HiveField(16)
  dynamic timeAgo;
  @HiveField(17)
  bool isUserTYping = false;
  @HiveField(18)
  bool? hasMutualFriends = false;

  ConversationModel({
    this.id,
    this.lastMessage,
    this.lastMessagePlainText,
    this.lastMessageFrom,
    this.lastMessageId,
    this.lastMessageStatus,
    this.isFriend,
    this.type,
    this.adminId,
    this.name,
    this.description,
    this.profilePicture,
    this.createdAt,
    this.updatedAt,
    this.conversationUsers,
    this.timeAgo,
    this.isBestFriend,
    this.hasMutualFriends,
  });

  ConversationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    lastMessage = json['last_message'] ?? '';
    lastMessagePlainText = json['last_message_plain_text'] ?? '';
    lastMessageFrom = json['last_message_from'];
    lastMessageId = json['last_message_id'];
    lastMessageStatus = json['last_message_status'] ?? false;
    isFriend = json['is_friend'] ?? false;
    type = json['type'] ?? "one-to-one";
    adminId = json['admin_id'];
    name = json['name'] ?? '';
    description = json['description'] ?? '';
    profilePicture = json['profile_picture'] ?? '';
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    if (json['conversation_users'] != null) {
      conversationUsers = <ConversationUserModel>[];
      json['conversation_users'].forEach((v) {
        conversationUsers?.add(ConversationUserModel.fromJson(v));
      });
    }
    setTimeAgo();
    isBestFriend = json['is_best_friend'];

    hasMutualFriends = json['has_mutual_friends'] ?? false;
  }

  setTimeAgo() {
    // Convert UNIX timestamp to DateTime
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(updatedAt! * 1000);

    // Define the date format
    DateFormat dateFormat = DateFormat('MM-dd-yyyy hh:mm a');

    // Format the DateTime object
    String formattedDate = dateFormat.format(dateTime);
    timeAgo = ConversationTime().timeAgoSinceDate(formattedDate.toString());
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['last_message'] = lastMessage;
    data['last_message_plain_text'] = lastMessagePlainText;
    data['last_message_from'] = lastMessageFrom;
    data['last_message_status'] = lastMessageStatus;
    data['last_message_id'] = lastMessageId;
    data['is_friend'] = isFriend;
    data['type'] = type;
    data['admin_id'] = adminId;
    data['name'] = name;
    data['description'] = description;
    data['profile_picture'] = profilePicture;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    if (conversationUsers != null) {
      data['conversation_users'] =
          conversationUsers!.map((v) => v.toJson()).toList();
    }
    data['is_best_friend'] = isBestFriend;
    data['has_mutual_friends'] = hasMutualFriends;
    return data;
  }
}

@HiveType(typeId: 23) // Assign a unique typeId for the FriendsModelUser
class ConversationUserModel {
  @HiveField(0)
  int? id;
  @HiveField(1)
  int? fkUserId;
  @HiveField(2)
  int? fkConversationId;
  @HiveField(3)
  String? type;
  @HiveField(4)
  int? createdAt;
  @HiveField(5)
  int? updatedAt;
  @HiveField(6)
  User? user;
  @HiveField(7)
  bool isOnline = false;

  int? fromMessageId;
  bool? lastMessageStatus;

  ConversationUserModel(
      {this.id,
      this.fkUserId,
      this.fkConversationId,
      this.type,
      this.createdAt,
      this.updatedAt,
      this.user});

  ConversationUserModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    fkConversationId = json['fk_conversation_id'];
    type = json['type'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    lastMessageStatus = json['last_message_status'] == 0 ? false : true;
    fromMessageId = json['from_message_id'];
    user = json['user'] != null ? User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['fk_conversation_id'] = fkConversationId;
    data['type'] = type;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['last_message_status'] = lastMessageStatus;
    data['from_message_id'] = fromMessageId;
    if (user != null) {
      data['user'] = user?.toJson();
    }
    return data;
  }
}
