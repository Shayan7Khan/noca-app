import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/models/responses/chat_response.dart';
import 'package:noca/core/models/responses/create_conversatin_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/router.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/chat_services.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/notifications_service.dart';
import 'package:noca/locator.dart';
import 'package:socket_io_client/socket_io_client.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/extensions/list.extension.core.dart';

class ChatViewModel extends BaseViewModel {
  ///log
  final _log = CustomLogger(className: "ChatViewModel");

  ///socket
  Socket? _socket;

  ///services
  final AuthService _authService = locator<AuthService>();
  final ChatService _chatService = locator<ChatService>();
  final DatabaseService _dbService = locator<DatabaseService>();

  ///response objects
  ChatResponse? chatResponse;
  Conversation? conversationResult;
  ConversationCreatedResponse? createConversationResponse;
  StreamSocket streamSocket = StreamSocket();

  ///keys
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  ///focus node
  FocusNode messageFocusNode = FocusNode();

  ///controllers
  //message controller
  TextEditingController messageController = TextEditingController();

  //controller to scroll
  ScrollController scrollController = ScrollController();

  ///Lists
  //list to show local messages
  List<Chat> messages = [];
  //list to show all messages from database
  List<Chat> chat = [];

  ///other user
  User? _targetUser;

  ///bool
  //message load bool
  bool isMessagesLoaded = false;
  // bool for emoji selected (either to show keyboard or emojis)
  bool isEmojiSelected = false;
  //to trigger other user type
  bool isTargetTyping = false;
  //to check other user status
  bool isUserOnline = false;
  //conversation
  bool isConversationLoaded = false;
  String postReportText = "";
  int reportItemId = -1;

  ///trigger typing
  Timer? _debounce;

  ///variables and objects
  int? myId;
  int? postId;
  PostModel? targetUserPost;
  final int? _targetUserId;
  User? get targetUser => _targetUser;
  int? get targetUserId => _targetUserId;

  ///int
  int chatIndex = 0;
  int debounceTime = 400;
  int? scrollableChatId;
  late BuildContext context;

  ///constructor
  ChatViewModel(
      this.context, this._targetUserId, this.scrollableChatId, conversationId,
      {this.targetUserPost}) {
    ///post id init
    postId = targetUserPost?.id;

    ///socket
    if (_targetUserId != null) _socket = _chatService.socket;

    ///message controller listener
    messageController.addListener(onTypingValueChange);

    notifyListeners();

    ///init
    initialSetup(conversationId);

    ///connect socket
    connectSocket();
  }

  ///init
  void initialSetup(int? conversationId) {
    myId = _authService.userProfile?.id;
    notifyListeners();
    if (_targetUserId != null) {
      setCurrentChatUserId();
      createConversation();
      checkUserStatus();
    } else {
      if (conversationId != null) {
        getMessages(conversationId: conversationId);
      }
    }
    addFocusListener();
  }

  ///set current chat user id
  void setCurrentChatUserId() {
    _log.d("setCurrentChatUserId");
    //notify in provider
    if (targetUserId != null) {
      currentChatUserId.value = targetUserId!;
      currentChatUserId.notifyListeners();
      _log.d(currentChatUserId.value);
    }
    notifyListeners();
  }

  ///set current chat user id
  void resetCurrentChatUserId() {
    _log.w("resetCurrentChatUserId");
    //notify in provider
    currentChatUserId = ValueNotifier(0);
    // ignore: invalid_use_of_protected_member
    currentChatUserId.notifyListeners();
    _log.d(currentChatUserId.value);
    notifyListeners();
  }

  ///focus listener
  void addFocusListener() {
    messageFocusNode.addListener(() {
      _log.d("focus listener");

      ///hide emoji container
      if (messageFocusNode.hasFocus) {
        isEmojiSelected = false;

        Future.delayed(const Duration(milliseconds: 300), () => scrollListUp());
      }
      notifyListeners();
    });
  }

  ///toggle emoji
  void toggleEmoji() {
    isEmojiSelected = !isEmojiSelected;

    if (messageFocusNode.hasFocus) {
      messageFocusNode.unfocus();
      messageFocusNode.canRequestFocus = false;
    }

    notifyListeners();
    if (isEmojiSelected) scrollListUp();
  }

  ///back button press
  void onWillPop(BuildContext context) {
    resetCurrentChatUserId();
    if (isEmojiSelected) {
      isEmojiSelected = false;
    } else {
      GoRouter.of(context).pop(true);
    }
    notifyListeners();
  }

  ///connect socket
  void connectSocket() {
    try {
      if (!(_socket?.connected ?? false)) {
        _socket?.connect();
        connectAndListen();
      }
      connectAndListen();
    } catch (e) {
      _log.e(e.toString());
    }
  }

  ///listen to socket
  void connectAndListen() async {
    _log.d("connectAndListen ================> $myId");
    _socket?.onConnect((socket) async {
      _log.d(myId);
      _socket?.emit("user", myId);
      checkUserStatus();
    });

    ///user receive a message
    _socket?.on('message', (msg) async {
      if (msg['conversationId'] == conversationResult?.id) {
        _log.d("receive message ${msg["message"]}");
        _log.d("receive message $msg");

        setMessage("destination", msg["message"]);
        scrollListUp();
      }
    });

    ///listen to message from database
    _socket?.on("database_messages", (data) {
      _log.w("database MESSAGE");
      var jsonData = Chat.fromJson(data);
      jsonData.post = targetUserPost;
      _log.w("jsonData => ${jsonData.toJson()}");
      targetUserPost = null;

      _log.w("jsonData.fkFromUserId => ${jsonData.fkFromUserId}");
      _log.w("myId => $myId");

      ///if my own msg
      if (jsonData.fkFromUserId == myId) {
        _log.d(jsonData.message);
        jsonData.type = "source";
      } else {
        ///emit seen for coming message
        _socket?.emit("seen", data);
        jsonData.type = "destination";
      }
      chat.add(jsonData);
      messages.add(jsonData);
      scrollListUp();
      notifyListeners();
    });

    ///listen to current user start typing
    _socket?.on("display", (data) async {
      isTargetTyping = true;
      notifyListeners();
    });

    ///listen to current user stopTyping
    _socket?.on("typing_stop", (data) async {
      isTargetTyping = false;
      notifyListeners();
    });
    //listen to current user status
    _socket?.on("status", (data) async {
      if (data != null) {
        if (data['id'] != null) {
          if (data['id'] == _targetUserId) {
            isUserOnline = data['isOnline'];
            _log.d("status of user ${data['isOnline']}");
          }
        }
      }
      notifyListeners();
    });

    ///listen to current user online
    _socket?.on("online", (id) async {
      if (id == _targetUserId) {
        isUserOnline = true;
        _log.d("online");
      }
      notifyListeners();
    });
    //listen to current user offline
    _socket?.on("offline", (id) async {
      _log.d("offline listened in chat view model");
      if (id == _targetUserId) {
        isUserOnline = false;
        _log.d("offline");
        notifyListeners();
      }
    });

    //listen to delivered messages
    _socket?.on("delivered", (chat) {
      _log.d("message delivered $chat");

      for (var element in messages) {
        if (element.id == chat["id"]) {
          if (element.status == "seen") {
            return;
          }
          _log.d("id matched ${element.id}");
          element.status = "delivered";
          notifyListeners();
        }
      }
    });

    ///
    _socket?.onDisconnect((data) => _log.w(data));

    //listen to seen messages
    _socket?.on("seen", (chat) {
      _log.d("message seen $chat");
      final chatt = Chat.fromJson(chat);
      if (chatt.fkFromUserId == myId) {
        for (var element in messages) {
          if (element.id == chatt.id) {
            element.status = "seen";
            notifyListeners();
          }
        }
      }
    });

    ///
    _socket?.onDisconnect((reason) async {
      _log.d('$reason');
      _socket?.emit("exit", myId);
    });
    _socket?.onError((e) => _log.d('error $e'));
    _socket?.onConnectError((data) => _log.d('connection error $data'));
  }

  ///checking online status
  void checkUserStatus() {
    var data = {
      "targetId": _targetUserId,
      "sourceId": myId,
    };
    _socket?.emit("status", data);
  }

  ///start typing
  void onTypingStart(String value) async {
    // Notify listeners to update UI based on text content
    notifyListeners();

    if (value.isNotEmpty) {
      var data = {
        "targetId": _targetUserId,
        "userId": myId,
        "msg": value,
        "conversationId": conversationResult?.id
      };
      _socket?.emit("typing", data);
    }
  }

  ///stop typing
  void stopTyping() {
    _log.d("stop type");
    var data = {
      "targetId": _targetUserId,
      "userId": myId,
      "conversationId": conversationResult?.id
    };
    _socket?.emit("typing_stop", data);
  }

  /// Check if message has content
  bool get hasMessageContent => messageController.text.trim().isNotEmpty;

  ///type value change
  void onTypingValueChange() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: debounceTime), () {
      stopTyping();
    });
  }

  ///send message
  void sendMessage() async {
    if (messageController.text.trim().isEmpty) return;
    scrollableChatId = 0;
    notifyListeners();

    //
    var message = {
      "message": messageController.text.trim(),
      "sourceId": myId,
      "targetId": _targetUserId,
      "conversationId": createConversationResponse?.body!.conversation?.id,
      "postId": postId,
      "post": targetUserPost,
    };

    if (_socket?.connected ?? false) {
      _socket?.emit("message", message);
    } else {
      _chatService.online();
      _socket?.emit("message", message);
    }
    _log.d(message);
    resetData();
    //
    scrollListUp();
    notifyListeners();
  }

  ///add your new message to list
  void addSourceMessageToLocalList(Chat msg) {
    messages.add(msg);
    notifyListeners();
  }

  ///reset
  void resetData() {
    messageController.clear();
    postId = null;
    notifyListeners();
  }

  ///get messages
  void getMessages({int? conversationId}) async {
    _log.d("getting messages");
    setState(ViewState.busy);
    try {
      chatResponse = await _dbService.getMessage(
          conversationId ??
              createConversationResponse!.body!.conversation!.id.validateNull,
          chatIndex);
      if (chatResponse?.success ?? false) {
        if (chatResponse?.body?.chat.isNotEmpty ?? false) {
          separateTargetSourceMessages(chatResponse!.body!.chat.validateNull);
        }
        incrementPageIndex();
      }
    } catch (e, s) {
      _log.e("Exception caught in ChatViewModel/getMessage $e");
      _log.e(s);
    }

    isMessagesLoaded = true;
    setState(ViewState.idle);
    notifyListeners();
    //focus text field
    focusTextField();
  }

  ///pagination
  void getNextPage() async {
    try {
      ChatResponse chatResponse = await _dbService.getMessage(
          createConversationResponse!.body!.conversation!.id.validateNull,
          chatIndex);

      if (chatResponse.success) {
        if (chatResponse.body!.chat.isNotEmpty) {
          separateTargetSourceMessages(chatResponse.body!.chat.validateNull);
          incrementPageIndex();
        }
      }

      isMessagesLoaded = true;
    } catch (e) {
      _log.e("Exception caught in ChatViewModel/getMessage $e");
    }
  }

  ///increase chat index
  void incrementPageIndex() {
    chatIndex += 1;
    notifyListeners();
  }

  ///reversed
  reversedChatList() {
    messages = List.from(messages.reversed);
    chat = List.from(chat.reversed);
    notifyListeners();
  }

  ///separate users
  void separateTargetSourceMessages(List<Chat> chatList) {
    for (var element in chatList) {
      ///if message from is current user
      if (element.fkFromUserId == myId) {
        ///my message (me)
        element.type = "source";
        if (element.status != "seen") {
          //emit seen a specific message
          _socket?.emit("seen", element.toJson());
        }
      } else {
        ///if message is from other user
        element.type = "destination";

        ///if status is not seen 'seen' it
        if (element.status != "seen") {
          //emit seen a specific message
          _socket?.emit("seen", element.toJson());
        }
      }

      ///add message at top of list to show
      messages.insert(0, element);

      ///add chat at top
      chat.insert(0, element);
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

  ///save message in local list (set)
  void setMessage(String type, String message) {
    Chat msg = Chat(message: message, status: 'send', type: type);
    messages.add(msg);
    notifyListeners();
  }

  ///create conversation
  void createConversation() async {
    _log.d(_targetUserId);
    setState(ViewState.busy);
    try {
      createConversationResponse =
          await _dbService.createConversation(_targetUserId);
      if (createConversationResponse != null) {
        if (createConversationResponse?.success ?? false) {
          ///
          conversationResult = createConversationResponse!.body!.conversation;
        }

        ///get messages once u get conversation
        if (conversationResult != null) {
          getMessages();
        } else {
          isMessagesLoaded = true;
        }
      }
    } catch (error, stackTrace) {
      _log.e("Exception caught in ChatViewModel/createConversation $error");
      _log.e(stackTrace);
    }
    isConversationLoaded = true;
    setState(ViewState.idle);
    notifyListeners();
  }

  selectReportItem(int index, String title) {
    reportItemId = index;
    postReportText = title;
    notifyListeners();
  }

  Future<void> reportUser() async {
    if (targetUserId == null) {
      return;
    }
    setState(ViewState.busy);
    try {
      final response =
          await _dbService.reportUser(targetUserId!, reason: postReportText);

      if (response.success) {
        GoRouter.of(context).push("/error_dialog", extra: {
          "title": "Report Submitted",
          "subTitle":
              "The user has been reported. We will investigate the issue and take necessary measures if required. Thank you for helping us maintain a safe community.",
          "icon": "$kFriendsUrl/warning1.png",
          "okButtonText": "Ok",
          "cancelButtonText": "No",
          "isIncludeCancelButton": false,
          "onPressed": () {
            // GoRouter.of(context).pop();
          }
        });
      } else {}
    } catch (e) {
      // log.e("Exception in report user $e");
    }
    setState(ViewState.idle);
  }

  deleteConversation() async {
    if (createConversationResponse?.body!.conversation?.id == null) {
      return;
    }
    setState(ViewState.busy);
    try {
      RequestResponse response = await _dbService.deleteConversation(
        createConversationResponse?.body?.conversation?.id ?? 0,
        messages.isEmpty ? null : messages.last.id,
      );

      if (response.success) {
        GoRouter.of(getContext!).pop();
      }
    } catch (e) {
      _log.e(e);
      setState(ViewState.idle);
    }

    setState(ViewState.idle);
    notifyListeners();
  }

  ///clear socket listeners
  clearSocketListeners() {
    _socket?.off("disconnect");
    _socket?.off("message");
    _socket?.off("connect");
    _socket?.off("offline");
    _socket?.off("online");
    _socket?.off("display");
    _socket?.off("typing_stop");
    _socket?.off("status");
    _socket?.off("database_messages");
  }

  @override
  void dispose() {
    _log.i("disponse");
    clearSocketListeners();
    scrollController.dispose();
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    super.dispose();
  }
}

// STEP1:  Stream setup
class StreamSocket {
  final _socketResponse = StreamController<String>(sync: true);

  void Function(String) get addResponse => _socketResponse.sink.add;

  Stream<String> get getResponse => _socketResponse.stream;

  void dispose() {
    // _socketResponse.close();
  }
}
