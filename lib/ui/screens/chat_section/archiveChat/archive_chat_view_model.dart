import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/models/responses/conversation_response.dart';
import 'package:noca/core/models/responses/goup_chat_response.dart';
import 'package:noca/core/models/responses/group_chats_response.dart';
import 'package:noca/core/models/responses/maps_api_response/archived_chats_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/repo/profile_repository/profile_repository.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/chat_services.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/screens/chat_section/group_chat/widgets/filter_chips.dart';
import 'package:socket_io_client/socket_io_client.dart';

class ArchivedConversationViewModel extends BaseViewModel {
  final log = CustomLogger(className: "ArchivedConversationViewModel");

  ///services
  final DatabaseService _dbService = locator<DatabaseService>();
  final ChatService chatService = locator<ChatService>();
  final AuthService authService = locator<AuthService>();
  final ProfileRepository _profileRepo = locator<ProfileRepository>();

  ///controller
  final ScrollController scrollController = ScrollController();

  ///keys
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  ///objects
  ConversationResponse? conversationResponse;

  // lists
  List<User> users = [];
  List<ConversationModel> conversationList = [];
  List<ConversationModel> searchconversationList = [];

  List<ConversationModel> archivedConversationList = [];
  List<GroupChatsBody> groupChatList = [];

  ///var
  bool isConversationLoaded = false;
  bool isArchivedLoaded = false;
  bool isGroupDataGet = false;

  int archivedCount = 0;

  ///enum
  ConversationType selectedFilter = ConversationType.all;
  ConversationType archivedSelectedFilter = ConversationType.all;

  // bool _dispose = false;
  late BuildContext context;
  final ChatService _chatService = locator<ChatService>();
  Socket? _socket;
  int conversationPageCount = 1;

  bool isSearchStarted = false;

  /////////
  /// variables for pagination locally
  List<ConversationModel> displayedConversations = [];
  int itemsPerPage = 10;
  int currentPage = 0;
  bool isLoading = false;
  bool hasMore = true;

  late Box conversationBox;

  ///opens the hive box for the feed list and initializes the post list and post type list

  ///constructor
  ArchivedConversationViewModel(this.context) {
    _socket = _chatService.socket;
    socketListening();
    getArchiveChats();
  }

  Future<bool> handleOnRefresh() async {
    await getArchiveChats(isRefresh: false);
    return true;
  }

  Future<void> _joinGroup(int? groupId) async {
    if (groupId == null) return;

    User? user = authService.userProfile;
    if (user == null) {
      final result = await _profileRepo.getProfile();
      if (result.success && result.data != null) {
        user = result.data;
      } else {
        return;
      }
    }

    final data = {"groupId": groupId, "userId": user!.id};
    _socket?.emit("join_group", data);
  }

  ///add to local list
  void addUserToList(user) {
    users.add(user);
    notifyListeners();
  }

  ///check if id is mine
  bool checkCurrentUser(int? id) {
    return id == authService.userProfile?.id ? true : false;
  }

  ///get descending order

  void sortList() {
    log.w("getDescendingOrder before ==>${archivedConversationList.length}");
    final newList = archivedConversationList
      ..sort((a, b) => (b.updatedAt ?? 0).compareTo(a.updatedAt ?? 0));

    archivedConversationList = newList;

    // saveHiveBoxForConversationList(archivedConversationList);
    log.w("getDescendingOrder after ==>${archivedConversationList.length}");
    notifyListeners();
  }

  readMessage(ConversationModel conversation) async {
    final currentUserFromConversation = getCurrentUser(conversation);

    final data = {
      "id": conversation.id,
      "userId": currentUserFromConversation?.user?.id,
    };
    log.w("readMessage data => $data");
    chatService.socket.emit("conversation_last_message", data);
  }

  Color handleTileColor(ConversationModel conversation) {
    final otherUser = getTargetUser(conversation);

    final isUnread = (otherUser?.lastMessageStatus == false) &&
        (conversation.lastMessage != null) &&
        (authService.userProfile?.id != conversation.lastMessageFrom);

    return isUnread ? kWhiteColor : kCyanBlueColor.withValues(alpha: 2);
  }

  bool isUnread({required ConversationModel conversation}) {
    //get other user from conversation
    final otherUser = getTargetUser(conversation);
    // final currentUserFromConversation = model.getCurrentUser(conversation);

    log.w("currentUserFromConversation.fkUserId => ${otherUser?.user?.id}");

    final isUnread = (otherUser?.lastMessageStatus == false) &&
        (conversation.lastMessage != null) &&
        (authService.userProfile?.id != conversation.lastMessageFrom);

    return isUnread ? true : false;
  }

  ConversationUserModel? getCurrentUser(ConversationModel conversation) {
    if (conversation.conversationUsers.isEmpty) return null;
    return (conversation.conversationUsers ?? []).firstWhere(
        (element) => element.user?.id == authService.userProfile?.id);
  }

  ///go to chat screen
  void referenceToChatScreen(ConversationModel conversation) async {
    late ChatUser chatUser;
    if (conversation.type == "group") {
      chatUser = ChatUser(
        id: conversation.id,
        firstName: conversation.name,
        lastName: "",
        imageUrl: conversation.profilePicture,
        isGroup: true,
      );
    } else {
      final user = getTargetUser(conversation);
      chatUser = ChatUser(
        id: user?.user?.id.validateNull,
        firstName: user?.user?.firstName.validateNull,
        lastName: user?.user?.lastName.validateNull,
        imageUrl: user?.user?.imageUrl.validateNull,
        conversationId: conversation.id,
      );
    }

    await GoRouter.of(context).push(
        "${AppRoutes.conversationPath}${AppRoutes.chatPath}",
        extra: {"user": chatUser});

    ///get conversation after when back to conversation screen
    getArchiveChats();
    // getConversations(isRefresh: false);
  }

  ConversationUserModel? getTargetUser(ConversationModel conversation) {
    return conversation.conversationUsers?.firstWhereOrNull(
        (element) => element.user?.id != authService.userProfile?.id);
  }

  ///listen socket here
  void socketListening() {
    chatService.socket.on(
      "last_message",
      (data) {
        log.w("last message recieved");

        ///find index of the conversation in the list
        final index = archivedConversationList
            .indexWhere((element) => element.id == data["fk_conversation_id"]);
        if (index == -1) {
          return;
        }

        // delivered
        chatService.socket.emit("delivered", data);

        archivedConversationList[index].lastMessage = data['message'];
        archivedConversationList[index].updatedAt = data['updatedAt'];
        archivedConversationList[index].lastMessageStatus = false;

        archivedConversationList[index].lastMessageFrom = data['fk_user_id'];
        getTargetUser(archivedConversationList[index])?.lastMessageStatus =
            false;

        notifyListeners();

        // conversationList = conversationList;
        archivedConversationList[index].setTimeAgo();
        sortList();

        // logs these
        //!(currentUserFromConversation?.lastMessageStatus ?? false) &&
        // conversation.lastMessage != null &&
        // viewModel.authService.userProfile?.id != conversation.lastMessageFrom;

        log.w(
            "foundConversation.lastMessageStatus => ${archivedConversationList[index].lastMessageStatus}");
        log.w(
            "foundConversation.lastMessage => ${archivedConversationList[index].lastMessage}");
        log.w(
            "foundConversation.lastMessageFrom => ${archivedConversationList[index].lastMessageFrom}");
      },
    );

    chatService.socket.on("group_message", (data) {
      // log.w(data);
      //add message to local list
      GroupChatObject groupChat = GroupChatObject.fromJson(data);
      log.w("authService.userProfile?.id => ${authService.userProfile?.id}");
      log.w("groupChat.user?.id => ${groupChat.user?.id}");
      for (ConversationModel element in (archivedConversationList)) {
        if (data["fk_conversation_id"] == element.id) {
          element.lastMessage = data['message'];
          element.lastMessagePlainText = data['plain_message'];
          element.updatedAt = data['updatedAt'];
          if (authService.userProfile?.id != data["fk_user_id"]) {
            element.lastMessageStatus = false;
          }
          element.setTimeAgo();
          sortList();
          notifyListeners();
        }
      }
    });

    ///user start typing
    chatService.socket.on("display", (data) async {
      // log.d("start typing");
      for (ConversationModel element in (archivedConversationList)) {
        // log.d("typing $data");
        if (data["conversationId"] == element.id) {
          element.isUserTYping = true;
          notifyListeners();
          Future.delayed(const Duration(seconds: 2), () {
            stopTyping(element);
          });
        }
      }
    });

    ///user stop typing
    chatService.socket.on("typing_stop", (data) async {
      log.d("stop typing");
      for (ConversationModel element in (archivedConversationList)) {
        if (data["conversationId"] == element.id) {
          element.isUserTYping = false;
          notifyListeners();
        }
      }

      notifyListeners();
    });

    ///listen to current user online
    chatService.socket.on("online", (id) async {
      for (ConversationModel element in (archivedConversationList)) {
        if (element.type == "one-to-one") {
          if (id == getTargetUser(element)?.fkUserId) {
            ConversationUserModel? user = getTargetUser(element);
            user?.user?.isOnline = true;
            notifyListeners();
            log.d("online");
          }
        }
      }
    });

    //listen to current user offline
    chatService.socket.on("offline", (id) async {
      log.d("offline listened in conversation view model");
      for (ConversationModel element in (archivedConversationList)) {
        if (element.type == "one-to-one") {
          log.d("offline user id => $id");
          log.d("get target user id => ${getTargetUser(element)?.fkUserId}");
          if (id == getTargetUser(element)?.fkUserId) {
            ConversationUserModel? user = getTargetUser(element);
            user?.user?.isOnline = false;
            notifyListeners();
            log.d("message ${element.lastMessage}");
            log.d("offline");
          }
        }
      }
    });
  }

  ///if user stop keyboard type
  void stopTyping(ConversationModel conversation) {
    conversation.isUserTYping = false;
    notifyListeners();
  }

  ///clear socket listeners
  void clearSocketListeners() {
    chatService.socket.off("last_message");
    chatService.socket.off("display");
    chatService.socket.off("typing_stop");
    chatService.socket.off('online');
    chatService.socket.off('offline');
    // chatService.socket.off("database_messages");
    chatService.socket.clearListeners();
  }

  ///friends profile
  void navigateToFriendsProfile(BuildContext context, userId) {
    GoRouter.of(context)
        .push(AppRoutes.friendsPath + AppRoutes.friendsProfilePath, extra: {
      "userId": userId,
    });
  }

  Future<bool> deleteConversation(ConversationModel conversation) async {
    setState(ViewState.busy);
    try {
      RequestResponse response = await _dbService.deleteConversation(
          conversation.id!, conversation.lastMessageId);
      setState(ViewState.idle);
      if (response.success) {
        return true;
      }
    } catch (e) {
      log.e(e);
    }

    notifyListeners();
    return false;
  }

  Future<bool> archiveConversation(ConversationModel conversation) async {
    setState(ViewState.busy);
    try {
      RequestResponse response = await _dbService.archiveChat(conversation.id!);

      if (response.success) {
        log.d("ArchiveResponse:${response.data}");
        conversationList
            .removeWhere((element) => element.id == conversation.id);

        /// Show a toast message
        Fluttertoast.showToast(
          msg: response.data['body'],
          toastLength: Toast.LENGTH_SHORT, // Duration: short or long
          gravity: ToastGravity.BOTTOM, // Position of the toast
          backgroundColor: kPrimaryColor, // Background color
          textColor: Colors.white, // Text color
          fontSize: 16.0, // Font size
        );

        getArchiveChats();
        setState(ViewState.idle);
        return true;
      }
    } catch (e) {
      log.e(e);
    } finally {
      setState(ViewState.idle);
    }
    return false;
  }

  void updateArchivedFilter(ConversationType filter) {
    archivedSelectedFilter = filter;

    ///
    ///do api calling here

    getArchiveChats();
    notifyListeners();
  }

  Future<void> getArchiveChats({bool isRefresh = true}) async {
    if (isRefresh) setState(ViewState.busy);
    try {
      log.d("ArchivedConversation");

      final ArchivedChatResponse response = await _dbService.getConversations(
          true, archivedSelectedFilter, 1, '');

      if (response.success) {
        archivedConversationList =
            response.body!.archivedConversations.validateNull;

        archivedCount = response.body!.totalArchivedConversations ?? 0;
        sortList();
        for (var element in archivedConversationList) {
          if (element.type == "group") {
            _joinGroup(element.id);
          }
        }
      } else {
        // Handle API failure
        log.e("Failed to fetch archived conversations: ${response.error}");
      }
    } catch (e, stackTrace) {
      // Log the exception and stack trace
      log.e("Error in getArchiveChats: $e", stackTrace: stackTrace);
    }
    isArchivedLoaded = true;
    if (isRefresh) setState(ViewState.idle);
    notifyListeners();
    socketListening();
  }

  bool isLoadingMoreChats = false;

  // getMoreArchiveChats
  Future<void> getMoreArchiveChats() async {
    // if (!hasMore) return;
    try {
      isLoadingMoreChats = true;
      notifyListeners();

      log.d("getMoreArchiveChats");

      final paginationIndex = getConversationListPaginationIndex();
      if (paginationIndex == -1) {
        log.d("no more chats");
        isLoadingMoreChats = false;
        notifyListeners();
        return;
      }

      final ArchivedChatResponse response = await _dbService.getConversations(
          true, archivedSelectedFilter, paginationIndex, '');

      if (response.success) {
        archivedConversationList
            .addAll(response.body!.archivedConversations.validateNull);
      }
    } catch (e, stackTrace) {
      log.e("Error in getMoreArchiveChats: $e", stackTrace: stackTrace);
    } finally {
      isLoadingMoreChats = false;
      notifyListeners();
    }
  }

  //get pagination index where the current list ends
  int getConversationListPaginationIndex() {
    // Only allow pagination when list length is an exact multiple of 10
    // 20 -> 2, 40 -> 3, 60 -> 4, 80 -> 5, ...
    // Otherwise, return -1 (no pagination)
    final int length = archivedConversationList.length;
    if (length < 20) return -1;
    if (length % 20 != 0) return -1;
    return (length ~/ 20) + 1;
  }

  @override
  Future<void> dispose() async {
    clearSocketListeners();
    // _dispose = true;
    scrollController.dispose();
    // if (conversationBox.isOpen) {
    //   closeHiveBox();
    // }
    super.dispose();
  }
}
