import 'package:hive/hive.dart';
import 'package:noca/core/models/other_models/mutual_friend_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/services/date_time_service.dart';
import 'package:intl/intl.dart';
part 'friends_request_model.g.dart';

@HiveType(typeId: 24) // Assign a unique typeId for the FriendsModel
class FriendRequest {
  @HiveField(0)
  int? id;
  @HiveField(1)
  int? fkSourceId;
  @HiveField(2)
  int? fkTargetId;
  @HiveField(3)
  String? status;
  @HiveField(4)
  String? note;
  @HiveField(5)
  dynamic createdAt;
  @HiveField(6)
  int? updatedAt;
  @HiveField(7)
  dynamic timeAgo;
  @HiveField(8)
  User? source;
  @HiveField(9)
  List<MutualFriendModel>? listOfMutualFriends;

  FriendRequest(
      {this.id,
      this.fkSourceId,
      this.fkTargetId,
      this.status,
      this.note,
      this.createdAt,
      this.updatedAt,
      this.timeAgo,
      this.source});

  FriendRequest.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkSourceId = json['fk_source_id'];
    fkTargetId = json['fk_target_id'];
    status = json['status'];
    note = json['note'];
    // createdAt = json['createdAt'];
    createdAt = DateFormat("dd MMM, yy hh:mm:ss a").format(
      DateTime.fromMillisecondsSinceEpoch(
          int.parse((json['createdAt'] ?? 0).toString()) * 1000),
    );
    if (createdAt != null) {
      timeAgo = DateTimeService().timeAgoSinceDate(createdAt.toString());
    }

    updatedAt = json['updatedAt'];
    source = json['source'] != null ? User.fromJson(json['source']) : null;
    if (json['listOfMutualFriends'] != null) {
      listOfMutualFriends = <MutualFriendModel>[];
      json['listOfMutualFriends'].forEach((v) {
        listOfMutualFriends!.add(MutualFriendModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    DateTime dateTime =
        DateFormat("dd MMM, yy hh:mm:ss a").parse(createdAt ?? '');

    int newcreatedAt = dateTime.millisecondsSinceEpoch ~/ 1000;

    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_source_id'] = fkSourceId;
    data['fk_target_id'] = fkTargetId;
    data['status'] = status;
    data['note'] = note;
    data['createdAt'] = newcreatedAt;
    data['updatedAt'] = updatedAt;
    if (source != null) {
      data['source'] = source?.toJson();
    }

    if (listOfMutualFriends != null) {
      data['listOfMutualFriends'] =
          listOfMutualFriends?.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
