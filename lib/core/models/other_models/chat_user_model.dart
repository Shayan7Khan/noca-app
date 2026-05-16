import 'package:noca/core/models/other_models/friends_profile_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/extensions/int.extension.core.dart';

class ChatUser {
  int? id;
  int? conversationId;
  String? firstName;
  String? lastName;
  String? imageUrl;
  bool? isPostReply;
  PostModel? post;
  int? chatId;
  bool isGroup = false;

  ChatUser(
      {required this.id,
      required this.firstName,
      required this.lastName,
      this.conversationId,
      required this.imageUrl,
      this.chatId,
      this.isPostReply = false,
      this.isGroup = false,
      this.post});

  ChatUser.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    imageUrl = json['image_url'];
    isPostReply = json['is_post_reply'];
    if (json['post'] != null) {
      post = PostModel.fromJson(json['post']);
    }
  }

  ChatUser.fromPostObj(PostModel userPost, bool postReply) {
    id = userPost.user.id.validateNull;
    firstName = userPost.user.firstName.validateNull;
    lastName = userPost.user.lastName.validateNull;
    imageUrl = userPost.user.imageUrl.validateNull;
    post = userPost;
    isPostReply = postReply;
  }

  ChatUser.fromUserObj(FriendsUserDataModel user) {
    id = user.id.validateNull;
    firstName = user.firstName.validateNull;
    lastName = user.lastName.validateNull;
    imageUrl = user.imageUrl.validateNull;
    isPostReply = false;
    post = null;
  }

  toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['image_url'] = imageUrl;
    data['is_post_reply'] = isPostReply;
    if (post != null) {
      data['post'] = post?.toJson();
    } else {
      data['post'] = null;
    }
    return data;
  }
}
