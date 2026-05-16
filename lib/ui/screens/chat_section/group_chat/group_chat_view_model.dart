import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/models/responses/chat_response.dart';
import 'package:noca/core/models/responses/create_group_response.dart';
import 'package:noca/core/models/responses/goup_chat_response.dart';
import 'package:noca/core/models/responses/group_info_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/functions/custom_functions.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/repo/profile_repository/profile_repository.dart';
import 'package:noca/core/routes/router.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/chat_services.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/screens/chat_section/chat/chat_view_model.dart';
import 'package:socket_io_client/socket_io_client.dart';

class GroupChatViewModel extends BaseViewModel {
  final log = CustomLogger(className: 'GroupChatViewModel');
  StreamSocket streamSocket = StreamSocket();
  final _dbService = locator<DatabaseService>();
  final _authService = locator<AuthService>();
  final ProfileRepository _profileRepo = locator<ProfileRepository>();

  AuthService get authService => _authService;

  ///bool
  //message load bool
  bool isMessagesLoaded = false;
  // bool for emoji selected (either to show keyboard or emojis)
  bool isEmojiSelected = false;
  FocusNode messageFocusNode = FocusNode();

  ///controllers
  //message controller
  TextEditingController messageController = TextEditingController();
  //controller to scroll
  ScrollController scrollController = ScrollController();

  //list to show all messages from database
  List<Chat> chat = [];

  final ChatService _chatService = locator<ChatService>();

  ///variables and objects
  int? myId;
  Socket? _socket;

  ///
  int groupId;

  ///keys
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  List<GroupChatObject> chatList = [];
  GroupModel? group;

  bool isGroupLoaded = false;

  GroupChatViewModel(this.groupId, GroupModel? group) {
    init(group, groupId);
  }

  init(GroupModel? group, groupId) async {
    setState(ViewState.busy);
    try {
      if (group == null) {
        GroupInfoResponse res = await _dbService.getGroupInfo(groupId);
        this.group = res.body!.group!;
        notifyListeners();
      } else {
        this.group = group;
      }
      await getGroupMessages();
      _socket = _chatService.socket;
      _listenToGroupMessages();
      await _joinGroup();
      focusField();
      isGroupLoaded = true;
      setState(ViewState.idle);
    } catch (e) {
      log.e("Error initializing group chat: $e");
      setState(ViewState.idle);
    }
    notifyListeners();
  }

  ///
  void animateAndFocus() {
    Future.delayed(const Duration(milliseconds: 800), () {
      messageFocusNode.requestFocus();
      scrollListUp();
    });
    notifyListeners();
  }

  ///text field animate and focus
  void focusTextField() {
    messageFocusNode.requestFocus();
    Future.delayed(const Duration(milliseconds: 800), () {
      scrollListUp();
    });
    notifyListeners();
  }

  /// and unfocus
  void unFocusTextField() {
    messageFocusNode.unfocus();
    messageFocusNode.canRequestFocus = false;
    notifyListeners();
  }

  /// get group messages
  Future<void> getGroupMessages() async {
    GroupChatResponse response =
        await _dbService.getMessagesFromSpecificGroup(groupId, 1);
    if (response.success) {
      group?.conversationUsers = response.conversationUsers;
      group?.conversationUsers.removeWhere(
          (element) => element.user?.id == authService.userProfile!.id);

      ///
      chatList = response.body ?? [];

      reversedChatList();
      Future.delayed(const Duration(milliseconds: 300), () {
        scrollListUp();
      });
    }
    isMessagesLoaded = true;
    notifyListeners();
  }

  ///reversed
  void reversedChatList() {
    chatList = List.from(chatList.reversed);
    notifyListeners();
  }

  ///send message
  void sendMessage() async {
    if (isEmojiSelected) isEmojiSelected = false;
    notifyListeners();
    // log.w(processedMessage.trim());
    // log.w(messageController.text.trim());

    // return;
    if (processedMessage.trim().isEmpty) {
      processedMessage = messageController.text.trim();
      return;
    }

    // Rebuild processedMessage with mentions (without '@')
    processedMessage = _buildProcessedMessage(messageController.text);

    log.w("Processed message: $processedMessage");

    //
    final message = {
      "message": messageController.text.trim(),
      "plain_message":
          processedMessage.trim(), //this is for mention users in message
      "senderId": authService.userProfile!.id,
      "groupId": groupId,
    };

    // Sample data for ChatGroup
    ChatGroup chatGroup = ChatGroup(
      id: group!.id,
      adminId: group!.adminId,
      groupName: group!.groupName,
      description: group!.description,
      profilePicture: group!.profilePicture,
      createdAt: group!.createdAt,
      updatedAt: group!.updatedAt,
    );

    // Sample data for GroupChatObject
    GroupChatObject groupChat = GroupChatObject(
      id: 0,
      message: messageController.text.trim(),
      plainMessage: processedMessage.trim(),
      senderId: authService.userProfile!.id,
      groupId: group!.id,
      createdAt: '',
      updatedAt: "",
      chatGroup: chatGroup,
      user: authService.userProfile,
    );

    chatList.add(groupChat);
    notifyListeners();

    //emit message
    if (!(_socket?.connected ?? false)) {
      _socket?.connect();
      await _joinGroup();
      _socket?.emit("group_message", message);
    } else {
      _socket?.emit("group_message", message);
    }
    // _log.d(message);
    //
    scrollListUp();
    processedMessage = '';
    messageController.clear();
    notifyListeners();
  }

  void _listenToGroupMessages() {
    _socket?.on("group_message", (data) {
      log.d(data);
      //add message to local list
      GroupChatObject groupChat = GroupChatObject.fromJson(data);
      if (groupChat.user?.id != authService.userProfile?.id) {
        chatList.add(groupChat);
      }
      isMessagesLoaded = true;
      notifyListeners();
      log.w(chatList.length);
      log.d("message received");
      scrollListUp();
    });
  }

  Future<void> _joinGroup() async {
    User? user = _authService.userProfile;
    if (user == null) {
      final result = await _profileRepo.getProfile();
      if (result.success && result.data != null) {
        user = result.data;
      } else {
        log.e("Failed to get user profile for joining group");
        return;
      }
    }

    final data = {"groupId": groupId, "userId": user!.id};
    _socket?.emit("join_group", data);
  }

  Future<void> deleteGroup(BuildContext context) async {
    // setState(ViewState.busy);
    try {
      RequestResponse response = await _dbService.deleteGroup(groupId);
      setState(ViewState.idle);
      if (response.success) {
        GoRouter.of(context).pop();
      } else {}
    } catch (e) {
      log.e(e);
      // setState(ViewState.idle);
    }
  }

  void toggleEmoji() {
    isEmojiSelected = !isEmojiSelected;

    if (messageFocusNode.hasFocus) {
      messageFocusNode.unfocus();
      messageFocusNode.canRequestFocus = false;
    }

    notifyListeners();
    if (isEmojiSelected) scrollListUp();
    notifyListeners();
  }

  ///animate scroll controller to extent
  void scrollListUp() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
          scrollController.position.maxScrollExtent + 250.0,
          duration: const Duration(milliseconds: 400),
          curve: Curves.bounceInOut);
    }
    notifyListeners();
  }

  void navigateToFriendsProfile(BuildContext context, userId) {
    GoRouter.of(context).push(
        AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
        extra: {"userId": userId});
  }

  Future<void> leaveGroup() async {
    setState(ViewState.busy);
    final res = await _dbService.leaveGroup(groupId);
    if (res.success) {
      successDialog("Success", res.data['body']);
    } else {
      showAuthDialog("Error", res.data['error'], getContext);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  void successDialog(String title, String msg) {
    GoRouter.of(getContext!).push("/responseDialog", extra: {
      'title': title,
      'subTitle': msg,
      'imageUrl': kCompleteImage,
      'buttonText': 'Ok',
      'onPressed': () {
        GoRouter.of(getContext!).pop();
        GoRouter.of(getContext!).pop();
      },
      'isLottie': false
    });
  }

  /// leave group when not on this screen
  void _leaveGroup() {
    _socket?.off("group_message");
    log.w("leave group");
    final data = {
      "groupId": groupId,
      "userId": locator<AuthService>().userProfile!.id
    };
    _socket?.emit("leave_group", data);
  }

  List<ConversationUserModel> filteredUsers = [];
  bool showSuggestions = false;
  String processedMessage = '';

  void onTextChanged(String value) {
    final cursorPosition = messageController.selection.baseOffset;
    if (value.isEmpty) {
      showSuggestions = false;
      processedMessage = '';
      notifyListeners();
      return;
    }

    // Find the '@' nearest to the cursor position
    final mentionIndex = value.lastIndexOf('@', cursorPosition - 1);

    // Check if '@' exists and is part of a valid mention
    if (mentionIndex != -1 &&
        (mentionIndex == 0 || value[mentionIndex - 1] == ' ') &&
        (cursorPosition > mentionIndex)) {
      log.w("mention someone ");
      final mentionQuery = value.substring(mentionIndex + 1, cursorPosition);

      filteredUsers = group!.conversationUsers
          .where((user) => (user.user?.fullName ?? '')
              .toLowerCase()
              .contains(mentionQuery.toLowerCase()))
          .toList();

      for (var user in filteredUsers) {
        log.i(user.user?.fullName ?? '');
      }

      // Show suggestions only if users match
      showSuggestions = filteredUsers.isNotEmpty;
      notifyListeners();
    } else {
      log.w("what the hell");
      showSuggestions = false;
      notifyListeners();
    }

    processedMessage = _buildProcessedMessage(messageController.text);

    // Always notify to update button state
    notifyListeners();
  }

  /// Check if message has content
  bool get hasMessageContent => messageController.text.trim().isNotEmpty;

  void focusField() {
    // Explicitly request focus back
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!messageFocusNode.hasFocus) {
        messageFocusNode.requestFocus();
      }
    });
  }

// List to keep track of mentions in the form of a map
  List<Map<String, dynamic>> mentions = [];

  void addMentionUser(ConversationUserModel replacement) {
    final text = messageController.text;
    final selection = messageController.selection;

    // Find the last '@' and replace the mention
    final mentionStart = text.lastIndexOf('@', selection.baseOffset - 1);

    if (mentionStart != -1) {
      // Extract text before and after the mention
      final beforeMention = text.substring(0, mentionStart + 1);
      final afterMention = text.substring(selection.baseOffset);

      // Replace the '@' mention with the user's full name
      final mentionText = '${replacement.user?.fullName ?? ''} ';
      final newText = beforeMention + mentionText + afterMention;

      // Add mention details to the list
      final userId = (replacement.user?.id ?? '0').toString();
      mentions.add({
        'id': userId,
        'name': replacement.user?.fullName ?? '',
        'start': mentionStart,
        'end': mentionStart + mentionText.length,
      });

      // Rebuild processedMessage with mentions (without '@')
      processedMessage = _buildProcessedMessage(newText);

      log.w("Processed message: $processedMessage");

      // Update the controller's text
      messageController.text = newText;

      // Hide suggestions and clear the filtered users list
      showSuggestions = false;
      filteredUsers = [];
      notifyListeners();

      // Place cursor after the replacement
      messageController.selection = TextSelection.fromPosition(
        TextPosition(
          offset: mentionStart + mentionText.length + 1,
        ),
      );
    } else {
      log.w("No '@' found before the cursor position.");
    }
  }

// Helper method to rebuild processedMessage
  String _buildProcessedMessage(String visibleText) {
    String result = visibleText;

    // Process each mention and replace @mentionName with [mention:id]
    for (var mention in mentions) {
      final mentionTag = '[mention:${mention['id']}]';
      final mentionName = mention['name'];

      log.w("mention tag: $mentionTag");
      log.w("mention name: $mentionName");

      // Use a regex to match @mentionName exactly, accounting for special characters and Unicode
      final regex = RegExp(r'@' +
          RegExp.escape(mentionName).replaceAllMapped(
              RegExp(r'\\u[0-9a-fA-F]{4}'),
              (match) => '\\\\u${match.group(0)}'));

      // Replace the matched @mentionName with the mention tag
      result = result.replaceAllMapped(regex, (match) => mentionTag);
    }

    // Now remove any stray @ symbols that are not part of a valid mention
    result = result.replaceAll(RegExp(r'(?<!\[mention:\d+\])@'), '');

    return result;
  }

  /// Function to get the cursor position
  int getCursorPosition() {
    return messageController.selection.baseOffset;
  }

  /// dispose
  @override
  dispose() {
    _leaveGroup();
    super.dispose();
  }
}

class GroupMember {
  int id;
  String name;

  GroupMember({required this.id, required this.name});

  factory GroupMember.fromJson(Map<String, dynamic> json) =>
      GroupMember(id: json['id'], name: json['name']);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}
