import 'package:flutter/widgets.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/routes/router.dart';
import 'package:socket_io_client/socket_io_client.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/friend_with_fof_for_group_res.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/chat_services.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';

class EventShareListViewModel extends BaseViewModel {
  final _dbService = locator<DatabaseService>();
  final _authService = locator<AuthService>();
  final _chatService = locator<ChatService>();
  final log = CustomLogger(className: "EventShareListViewModel");
  bool isFriendsDataLoaded = false;
  final FocusNode messageFocusNode = FocusNode();
  final TextEditingController messageController = TextEditingController();

  Socket? _socket;
  int? myId;
  int? conversationId;
  List<CommonModelForUsersAndConversations>
      commonModelForUsersAndConversations = [];

  List<CommonModelForUsersAndConversations> selectedUsers = [];
  List<CommonModelForUsersAndConversations> searchResult = [];

  bool isSearchStarted = false;

  PostModel? targetUserPost = PostModel.dummyPost();

  EventShareListViewModel(PostModel userPost) {
    targetUserPost = userPost;
    myId = _authService.userProfile?.id;
    _socket = _chatService.socket;
    initialize();
  }

  void initialize() {
    _fetchFriendsWithFof();
    _connectSocket();
  }

  void _connectSocket() {
    if (!(_socket?.connected ?? false)) {
      _socket?.connect();
    }
  }

  void _fetchFriendsWithFof() async {
    // setState(ViewState.busy);
    try {
      FriendWithFriendsOfFriendsForGroupResponse friendsResponse =
          await _dbService.getUsersAndGroups();
      if (friendsResponse.success ?? false) {
        _processFriendsGroupResponse(friendsResponse);
      }
    } catch (e, stackTrace) {
      log.e("Error fetching friends: $e");
      log.e(stackTrace);
    }
    isFriendsDataLoaded = true;
    // setState(ViewState.idle);
    notifyListeners();
  }

  void _processFriendsGroupResponse(
      FriendWithFriendsOfFriendsForGroupResponse friendsResponse) {
    final friends = friendsResponse.body?.friends ?? [];
    final friendsOfFriends = friendsResponse.body?.friendsOfFriends ?? [];
    final groups = friendsResponse.body?.groups ?? [];

    for (var friend in friends) {
      commonModelForUsersAndConversations.add(
          CommonModelForUsersAndConversations(
              id: friend.id,
              type: "user",
              title: "${friend.firstName} ${friend.lastName}",
              subTitle: friend.userName ?? "",
              leadingImageUrl: friend.imageUrl ?? "",
              createdAt: friend.createdAt.toString(),
              updatedAt: friend.updatedAt.toString(),
              relation:
                  friend.isbestFriend == 'true' ? 'bestFriend' : 'friend'));
    }
    for (var friend in friendsOfFriends) {
      commonModelForUsersAndConversations
          .add(CommonModelForUsersAndConversations(
        id: friend.id,
        type: "user",
        title: "${friend.firstName} ${friend.lastName}",
        subTitle: friend.userName ?? "",
        leadingImageUrl: friend.imageUrl ?? "",
        createdAt: friend.createdAt.toString(),
        updatedAt: friend.updatedAt.toString(),
        relation: 'friendOfFriend',
      ));
    }

    for (var group in groups) {
      commonModelForUsersAndConversations
          .add(CommonModelForUsersAndConversations(
        id: group.id!,
        type: "group",
        title: group.name ?? "",
        subTitle: group.description ?? "",
        leadingImageUrl: group.profilePicture ?? "",
        createdAt: group.createdAt.toString(),
        updatedAt: group.updatedAt.toString(),
        relation: '',
        isGroup: true,
      ));
    }

    ////descending order
    commonModelForUsersAndConversations.sort((a, b) {
      return b.createdAt!.compareTo(a.createdAt!);
    });

    notifyListeners();
  }

  Future<void> sendMessage() async {
    final userIds = _getUsersIds();
    final groupIds = _getGroupIds();
    final message = {
      "message": messageController.text.trim(),
      "sourceId": myId,
      "usersIds": userIds,
      "groupIds": groupIds,
      "eventId": targetUserPost?.id ?? 0,
    };

    ///check if socket connect if not connect, connect it first
    if (!(_socket?.connected ?? false)) {
      _socket?.connect();
    }

    _socket?.emit("share_event", message);

    // setState(ViewState.busy);
    Fluttertoast.showToast(msg: "Event shared successfully");
    GoRouter.of(getContext!).pop();
  }

  ///get users ids
  _getUsersIds() {
    return selectedUsers
        .where((element) => element.type == "user")
        .map((e) => e.id)
        .toList();
  }

  ///get groups ids
  _getGroupIds() {
    return selectedUsers
        .where((element) => element.type == "group")
        .map((e) => e.id)
        .toList();
  }

  void onSelectedGroup(CommonModelForUsersAndConversations object) {
    bool exists = ifExists(object);

    if (exists) {
      selectedUsers.removeWhere((element) => element.id == object.id);
      notifyListeners();
    } else {
      selectedUsers.add(object);
      notifyListeners();
    }
  }

  ifExists(CommonModelForUsersAndConversations object) {
    return selectedUsers.any((model) => model.id == object.id);
  }

  void onSearchTextChanged(String text) {
    searchResult.clear();
    if (text.isEmpty) {
      _resetSearch();
    } else {
      _performSearch(text.toLowerCase());
    }
    // Always notify to update button state
    notifyListeners();
  }

  /// Check if message has content
  bool get hasMessageContent => messageController.text.trim().isNotEmpty;

  void _performSearch(String searchText) {
    searchResult.addAll(commonModelForUsersAndConversations.where(
      (user) => _friendContainsSearchText(user, searchText),
    ));
    _setSearchStarted(true);
  }

  bool _friendContainsSearchText(
      CommonModelForUsersAndConversations user, String searchText) {
    return (user.title.toLowerCase().contains(searchText)) ||
        (user.subTitle.toLowerCase().contains(searchText));
  }

  void _resetSearch() {
    isSearchStarted = false;
    notifyListeners();
  }

  void _setSearchStarted(bool value) {
    isSearchStarted = value;
    notifyListeners();
  }
}

class CommonModelForUsersAndConversations {
  final int id;
  final String type;
  final String title;
  final String subTitle;
  final String leadingImageUrl;
  final String relation;
  final String? createdAt;
  final String? updatedAt;
  final bool isGroup;

  CommonModelForUsersAndConversations({
    required this.id,
    required this.type,
    required this.title,
    required this.subTitle,
    required this.leadingImageUrl,
    required this.relation,
    this.isGroup = false,
    this.createdAt,
    this.updatedAt,
  });

  CommonModelForUsersAndConversations.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        type = json['type'],
        title = json['title'],
        subTitle = json['subTitle'],
        relation = json['relation'] ?? "",
        leadingImageUrl = json['leadingImageUrl'],
        createdAt = json['createdAt'],
        isGroup = false,
        updatedAt = json['updatedAt'];

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['type'] = type;
    data['title'] = title;
    data['subTitle'] = subTitle;
    data['leadingImageUrl'] = leadingImageUrl;
    data['relation'] = relation;
    data['is_group'] = isGroup;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
