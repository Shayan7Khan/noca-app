import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/top_status.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/int.extension.core.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/models/responses/goup_chat_response.dart';
import 'package:noca/core/models/responses/group_chats_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/repo/conversation_repository/conversation_repository.dart';
import 'package:noca/core/repo/profile_repository/profile_repository.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/chat_services.dart';
import 'package:noca/core/services/connectivity_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import 'package:collection/collection.dart';
import 'package:noca/ui/custom_widgets/other/connectivity_snackbar.dart';
import 'package:noca/ui/screens/chat_section/group_chat/widgets/filter_chips.dart';
import 'package:socket_io_client/socket_io_client.dart';

class ConversationViewModel extends BaseViewModel {
  final log = CustomLogger(className: "ConversationViewModel");

  /// Services & Repositories
  final DatabaseService _dbService = locator<DatabaseService>();
  final ChatService chatService = locator<ChatService>();
  final ProfileRepository _profileRepo = locator<ProfileRepository>();
  final ConversationRepository _conversationRepo =
      locator<ConversationRepository>();
  final AuthService authService = locator<AuthService>();
  final ConnectivityService _connectivity = locator<ConnectivityService>();

  /// Stream subscription for connectivity changes
  StreamSubscription<bool>? _connectivitySubscription;

  /// Controllers
  final TextEditingController searchController = TextEditingController();

  /// Keys
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  /// Lists
  List<User> users = [];
  List<ConversationModel> conversationList = [];
  List<ConversationModel> searchconversationList = [];
  List<ConversationModel> archivedConversationList = [];
  List<GroupChatsBody> groupChatList = [];

  /// Variables
  bool isConversationLoaded = false;
  bool isArchivedLoaded = false;
  bool isGroupDataGet = false;
  bool isLoadingMoreChats = false;
  bool isRefreshing = false;
  bool hasDataFromCache = false;
  bool isOffline = false;
  bool hasNoDataToShow = false;
  int archivedCount = 0;
  TopStatus topStatus = TopStatus.hidden;

  /// Enums
  ConversationType selectedFilter = ConversationType.all;
  ConversationType archivedSelectedFilter = ConversationType.all;

  late BuildContext context;
  final ChatService _chatService = locator<ChatService>();
  Socket? _socket;

  bool isSearchStarted = false;
  int chatLoadingIndex = 1;
  String searchText = '';

  /// Constructor
  ConversationViewModel(this.context) {
    _socket = _chatService.socket;
    log.w("archivedCount Before $archivedCount");
    _syncLoadCache();
    init();
    socketListening();
  }

  /// Sync load cache immediately in constructor
  void _syncLoadCache() {
    final syncCache = _conversationRepo.getCachedConversationsSync();
    if (syncCache != null &&
        syncCache.data != null &&
        syncCache.data!.conversations.isNotEmpty) {
      conversationList = List.from(syncCache.data!.conversations);
      archivedCount = syncCache.data!.archivedCount;
      hasDataFromCache = true;
      isConversationLoaded = true;
      hasNoDataToShow = false;
      isOffline = !syncCache.isConnected;
      log.d(
          'CONSTRUCTOR: Instant cache load - ${conversationList.length} conversations');
    } else {
      isConversationLoaded = false;
      hasNoDataToShow = false;
    }
  }

  /// Resets everything in memory (debug testing or logout)
  void clearLocalData() {
    conversationList.clear();
    archivedConversationList.clear();
    isConversationLoaded = false;
    hasDataFromCache = false;
    hasNoDataToShow = false;
    chatLoadingIndex = 1;
    archivedCount = 0;
    notifyListeners();
  }

  /// Initialize conversations
  Future<void> init({bool forceReload = false}) async {
    // Ensure repository is initialized
    await _conversationRepo.ensureInitialized();

    // Prevents shimmers from showing even when online
    if (!forceReload && isConversationLoaded && conversationList.isNotEmpty) {
      log.d('Cache already loaded in constructor - skipping reinit');
      _setupConnectivityListener();

      final isConnected = await _connectivity.checkConnection();
      isOffline = !isConnected;

      if (isConnected) {
        log.d('Online with cache - triggering silent background refresh');
        handleOnRefresh(isRefresh: false);
      } else {
        showOffline();
      }
      return;
    }

    // If constructor didn't load cache, try sync cache again
    final syncCache = _conversationRepo.getCachedConversationsSync();

    if (syncCache != null &&
        syncCache.data != null &&
        syncCache.data!.conversations.isNotEmpty) {
      // Show cache immediately
      conversationList = syncCache.data!.conversations;
      archivedCount = syncCache.data!.archivedCount;
      hasDataFromCache = true;
      isConversationLoaded = true;
      hasNoDataToShow = false;
      isOffline = !syncCache.isConnected;

      log.d(
          'INIT: Showing ${conversationList.length} conversations from sync cache!');
      notifyListeners();

      // Setup connectivity and refresh in background
      _setupConnectivityListener();

      if (!isOffline) {
        log.d('Online with cache - triggering silent background refresh');
        handleOnRefresh(isRefresh: false);
      } else {
        showOffline();
      }
    } else {
      // No sync cache available, fall back to async loading
      log.d('No sync cache, loading async...');
      _setupConnectivityListener();
      await _loadCachedDataFirst();

      if (hasDataFromCache && conversationList.isNotEmpty) {
        log.d('Cache found with ${conversationList.length} conversations');

        if (!isOffline) {
          log.d('Online with cache - triggering silent background refresh');
          handleOnRefresh(isRefresh: false);
        } else {
          showOffline();
        }
      } else {
        if (isOffline) {
          log.d('No cache and offline - will show No Internet widget');
        } else {
          log.d(
              'No cache and online - showing shimmers and loading fresh data');
          isConversationLoaded = false;
          showLoading();
          notifyListeners();
          await Future.delayed(const Duration(milliseconds: 200));
          handleOnRefresh(isRefresh: false);
        }
      }
    }
  }

  /// Setup connectivity listener
  void _setupConnectivityListener() {
    _connectivitySubscription = _connectivity.connectionStream.listen(
      (isConnected) {
        log.d('Connectivity changed: ${isConnected ? "ONLINE" : "OFFLINE"}');

        final wasOffline = isOffline;
        isOffline = !isConnected;

        if (!isConnected) {
          // Just went offline
          showOffline();
        } else if (wasOffline && isConnected) {
          // Back online!
          onBackOnline();
        } else {
          hideTopStatus();
        }

        notifyListeners();
      },
    );
  }

  /// Load cached data first for immediate display
  Future<void> _loadCachedDataFirst() async {
    log.d('Loading cached data...');

    final cachedResult = await _conversationRepo.getCachedConversations();
    isOffline = !cachedResult.isConnected;

    if (cachedResult.data != null &&
        cachedResult.data!.conversations.isNotEmpty) {
      conversationList = cachedResult.data!.conversations;
      archivedCount = cachedResult.data!.archivedCount;
      hasDataFromCache = true;
      isConversationLoaded = true;
      hasNoDataToShow = false;

      log.d('Loaded ${conversationList.length} conversations from cache');

      if (isOffline) {
        Future.delayed(const Duration(milliseconds: 500), () {
          ConnectivitySnackbar.showCachedData(context);
        });
      }
    } else {
      hasDataFromCache = false;

      if (isOffline) {
        hasNoDataToShow = true;
        isConversationLoaded = true;
        log.d('No cache and offline - showing no data UI');
      } else {
        hasNoDataToShow = false;
        isConversationLoaded = false;
        log.d('No cache but online - will fetch from API');
      }
    }

    notifyListeners();
  }

  void toggleMoreChatsLoader(bool status) {
    isLoadingMoreChats = status;
    notifyListeners();
  }

  Future<bool> handleOnRefresh({bool isRefresh = false}) async {
    log.w("@handleOnRefresh");

    showLoading();

    if (isRefresh) {
      setState(ViewState.busy);
      isRefreshing = true;
    }

    if (conversationList.isEmpty) {
      isConversationLoaded = false;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 200));
    }

    chatLoadingIndex = 1;

    log.w("chatLoadingIndex $chatLoadingIndex");
    await getConversations(isRefresh: false);
    await getArchiveChats(isRefresh: false);

    if (isRefresh) {
      setState(ViewState.idle);
      isRefreshing = false;
    }

    hideTopStatus();
    return true;
  }

  /// Get conversations using repository
  Future<void> getConversations({bool isRefresh = true}) async {
    log.w("@getConversation");
    log.w("currentTabIndex $chatLoadingIndex");

    // Check connectivity before fetching
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      log.d("getConversations() - No internet connection");
      isOffline = true;
      if (context.mounted) {
        ConnectivitySnackbar.showOffline(context);
      }
      // Keep current loaded state if we have cache
      if (!hasDataFromCache) {
        isConversationLoaded = true;
      }
      if (isRefresh) setState(ViewState.idle);
      notifyListeners();
      return;
    }

    if (isRefresh) setState(ViewState.busy);

    try {
      final result = await _conversationRepo.getConversations(
        page: chatLoadingIndex,
        isArchived: false,
        filter: selectedFilter,
        searchText: searchText,
      );

      if (result.success && result.data != null) {
        archivedCount = result.data!.archivedCount;
        log.w("archivedCount After $archivedCount");
        conversationList = result.data!.conversations;
        searchconversationList = conversationList;

        // Update state flags after successful fetch
        hasDataFromCache = false; // Now we have fresh data
        hasNoDataToShow = false;
        isOffline = false;

        // Sort conversations
        getDescendingOrder();
        incrementLoadingIndex();

        // Join groups
        for (var element in conversationList) {
          if (element.type == "group") {
            _joinGroup(element.id);
          }
        }
      } else {
        log.e("Failed to fetch conversations: ${result.errorMessage}");
      }
    } catch (e, s) {
      log.e("@getConversations Exception $e");
      log.e(s);

      final stillConnected = await _connectivity.checkConnection();
      if (!stillConnected && context.mounted) {
        isOffline = true;
        ConnectivitySnackbar.showOffline(context);
      }
    }

    if (isRefresh) setState(ViewState.idle);
    isConversationLoaded = true; // Always set to true after fetch attempt
    notifyListeners();
    socketListening();
  }

  Future<void> getMoreConversations() async {
    // Prevent pagination during refresh
    if (isRefreshing) {
      log.w("Skipping pagination - refresh in progress");
      return;
    }

    // Check connectivity
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      if (context.mounted) {
        ConnectivitySnackbar.showOffline(context);
      }
      return;
    }

    try {
      toggleMoreChatsLoader(true);

      await Future.delayed(const Duration(seconds: 1), () async {
        final int pageIndex = getConversationListPaginationIndex();
        if (pageIndex == -1) {
          log.w("Pagination suppressed: list length not at page boundary");
          toggleMoreChatsLoader(false);
          return;
        }

        final result = await _conversationRepo.getMoreConversations(
          page: pageIndex,
          isArchived: false,
          filter: selectedFilter,
          searchText: '',
        );

        toggleMoreChatsLoader(false);

        if (result.success &&
            result.data != null &&
            result.data!.conversations.isNotEmpty) {
          conversationList.addAll(result.data!.conversations);
          incrementLoadingIndex();

          // Join groups
          for (var element in result.data!.conversations) {
            if (element.type == "group") {
              _joinGroup(element.id);
            }
          }

          notifyListeners();
        }
      });
    } catch (e, s) {
      log.e("@getMoreConversations Exception $e");
      log.e(s);
    }

    isConversationLoaded = true;
    toggleMoreChatsLoader(false);
    notifyListeners();
    socketListening();
  }

  int getConversationListPaginationIndex() {
    final int length = conversationList.length;
    if (length < 20) return -1;
    if (length % 20 != 0) return -1;
    return (length ~/ 10) + 1;
  }

  void incrementLoadingIndex() {
    chatLoadingIndex += 1;
    notifyListeners();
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

  /// Add to local list
  void addUserToList(user) {
    users.add(user);
    notifyListeners();
  }

  /// Check if id is mine
  bool checkCurrentUser(int? id) {
    return id == authService.userProfile?.id ? true : false;
  }

  /// Get descending order
  void getDescendingOrder() {
    log.w("getDescendingOrder before ==>${conversationList.length}");
    final newList = conversationList
      ..sort((a, b) => (b.updatedAt ?? 0).compareTo(a.updatedAt ?? 0));
    conversationList = newList;

    // Update cache
    _conversationRepo.updateCachedConversations(conversationList);

    log.w("getDescendingOrder after ==>${conversationList.length}");
    notifyListeners();
  }

  void getOrder() {
    log.w("getDescendingOrder before ==>${archivedConversationList.length}");
    final newList = archivedConversationList
      ..sort((a, b) => (b.updatedAt ?? 0).compareTo(a.updatedAt ?? 0));

    archivedConversationList = newList;
    log.w("getDescendingOrder after ==>${archivedConversationList.length}");
    notifyListeners();
  }

  /// Read message
  void readMessage(ConversationModel conversation) async {
    final currentUserFromConversation = getCurrentUser(conversation);

    final data = {
      "id": conversation.id,
      "userId": currentUserFromConversation?.user?.id,
    };
    chatService.socket.emit("conversation_last_message", data);
    notifyListeners();
  }

  /// Go to chat screen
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

    handleOnRefresh(isRefresh: false);
  }

  ConversationUserModel? getTargetUser(ConversationModel conversation) {
    if (conversation.conversationUsers.isEmpty) return null;
    return (conversation.conversationUsers ?? []).firstWhereOrNull(
        (element) => element.user?.id != authService.userProfile?.id);
  }

  ConversationUserModel? getCurrentUser(ConversationModel conversation) {
    if (conversation.conversationUsers.isEmpty) return null;
    return (conversation.conversationUsers ?? []).firstWhereOrNull(
        (element) => element.user?.id == authService.userProfile?.id);
  }

  /// Socket listening
  void socketListening() {
    chatService.socket.on(
      "last_message",
      (data) {
        log.w("last message recieved");

        final foundConversation = conversationList.firstWhereOrNull(
            (element) => element.id == data["fk_conversation_id"]);
        if (foundConversation == null) {
          return;
        }

        chatService.socket.emit("delivered", data);

        foundConversation.lastMessage = data['message'];
        foundConversation.updatedAt = data['updatedAt'];

        final otherUser = getTargetUser(foundConversation);
        foundConversation.lastMessageFrom = otherUser?.id;

        final currentUserFromConversation = getCurrentUser(foundConversation);
        currentUserFromConversation?.lastMessageStatus = false;
        foundConversation.setTimeAgo();

        notifyListeners();
        getDescendingOrder();
      },
    );

    chatService.socket.on("group_message", (data) {
      GroupChatObject groupChat = GroupChatObject.fromJson(data);
      log.w("authService.userProfile?.id => ${authService.userProfile?.id}");
      log.w("groupChat.user?.id => ${groupChat.user?.id}");

      for (ConversationModel element in (conversationList)) {
        if (data["fk_conversation_id"] == element.id) {
          element.lastMessage = data['message'];
          element.lastMessagePlainText = data['plain_message'];
          element.updatedAt = data['updatedAt'];

          if (authService.userProfile?.id != data["fk_user_id"]) {
            final otherUser = getTargetUser(element);
            element.lastMessageFrom = otherUser?.id;

            final currentUserFromConversation = getCurrentUser(element);
            currentUserFromConversation?.lastMessageStatus = false;
          }
          element.setTimeAgo();
          getDescendingOrder();
          notifyListeners();
        }
      }
    });

    chatService.socket.on("display", (data) async {
      for (ConversationModel element in (conversationList)) {
        if (data["conversationId"] == element.id) {
          element.isUserTYping = true;
          notifyListeners();
          Future.delayed(const Duration(seconds: 2), () {
            stopTyping(element);
          });
        }
      }
    });

    chatService.socket.on("typing_stop", (data) async {
      log.d("stop typing");
      for (ConversationModel element in (conversationList)) {
        if (data["conversationId"] == element.id) {
          element.isUserTYping = false;
          notifyListeners();
        }
      }
      notifyListeners();
    });

    chatService.socket.on("online", (id) async {
      for (ConversationModel element in (conversationList)) {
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

    chatService.socket.on("offline", (id) async {
      log.d("offline listened in conversation view model");
      for (ConversationModel element in (conversationList)) {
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

  void stopTyping(ConversationModel conversation) {
    conversation.isUserTYping = false;
    notifyListeners();
  }

  void clearSocketListeners() {
    chatService.socket.off("last_message");
    chatService.socket.off("group_message");
    chatService.socket.off("display");
    chatService.socket.off("typing_stop");
    chatService.socket.off('online');
    chatService.socket.off('offline');
    chatService.socket.clearListeners();
  }

  void navigateToFriendsProfile(BuildContext context, userId) {
    GoRouter.of(context).push(
        AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
        extra: {"userId": userId});
  }

  void onSearchTextChanged(String text) {
    searchText = text.toLowerCase();
    if (text.isEmpty) {
      resetSearch();
      return;
    }
    handleOnRefresh(isRefresh: true);
    _setSearchStarted(true);
    notifyListeners();
  }

  void resetSearch() {
    isSearchStarted = false;
    notifyListeners();
  }

  void _setSearchStarted(bool value) {
    isSearchStarted = value;
    notifyListeners();
  }

  Future<bool> actionDeleteConversation(ConversationModel conversation) async {
    conversationList.removeWhere((element) => element.id == conversation.id);
    notifyListeners();

    // Update cache
    await _conversationRepo.updateCachedConversations(conversationList);

    Fluttertoast.showToast(
      msg: "Conversation deleted successfully",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: kPrimaryColor,
      textColor: Colors.white,
      fontSize: 16.0,
    );

    await deleteConversation(conversation);
    return true;
  }

  Future<bool> deleteConversation(ConversationModel conversation) async {
    try {
      RequestResponse response = await _dbService.deleteConversation(
          conversation.id!, conversation.lastMessageId);
      if (response.success) {
        return true;
      }
    } catch (e) {
      log.e(e);
    }

    notifyListeners();
    return false;
  }

  Future<bool> actionArchieveConversation(
      ConversationModel conversation) async {
    conversationList.removeWhere((element) => element.id == conversation.id);
    notifyListeners();

    archivedCount += 1;

    // Update cache
    await _conversationRepo.updateCachedConversations(conversationList);
    await _conversationRepo.updateArchivedCount(archivedCount);

    notifyListeners();

    Fluttertoast.showToast(
      msg: "Conversation archived successfully",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: kPrimaryColor,
      textColor: Colors.white,
      fontSize: 16.0,
    );

    await archiveConversation(conversation);
    return true;
  }

  Future<bool> archiveConversation(ConversationModel conversation) async {
    try {
      RequestResponse response = await _dbService.archiveChat(conversation.id!);

      if (response.success) {
        log.d("ArchiveResponse:${response.data}");
        getArchiveChats(isRefresh: false);
        return true;
      }
    } catch (e) {
      log.e(e);
    }
    return false;
  }

  void updateConversationFilter(ConversationType filter) {
    selectedFilter = filter;
    notifyListeners();
    handleOnRefresh(isRefresh: true);
  }

  void updateArchivedFilter(ConversationType filter) {
    archivedSelectedFilter = filter;
    getArchiveChats();
    notifyListeners();
  }

  Future<void> getArchiveChats({bool isRefresh = true}) async {
    if (isRefresh) setState(ViewState.busy);

    try {
      log.d("ArchivedConversation");

      final result = await _conversationRepo.getConversations(
        page: 1,
        isArchived: true,
        filter: archivedSelectedFilter,
        searchText: '',
      );

      if (result.success && result.data != null) {
        archivedConversationList = result.data!.conversations;
        archivedCount = result.data!.archivedCount;
        getOrder();
      } else {
        log.e("Failed to fetch archived conversations: ${result.errorMessage}");
      }
    } catch (e, stackTrace) {
      log.e("Error in getArchiveChats: $e", stackTrace: stackTrace);
    }

    isArchivedLoaded = true;
    if (isRefresh) setState(ViewState.idle);
    notifyListeners();
    socketListening();
  }

  void createNewConversation() {
    GoRouter.of(context).push('/new_chat');
  }

  bool checkIfGroupConversation(ConversationModel conversation) =>
      conversation.type == "group";

  void openChat(ConversationModel conversation) {
    GoRouter.of(context).push(
      '/chat_screen',
      extra: {'conversation': conversation},
    );
  }

  /// Show loading status
  void showLoading() {
    topStatus = TopStatus.loading;
    notifyListeners();
  }

  /// Show offline status with auto-hide
  void showOffline() {
    topStatus = TopStatus.offline;
    notifyListeners();
    // Keep it visible for 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (topStatus == TopStatus.offline) {
        hideTopStatus();
      }
    });
  }

  /// Hide top status
  void hideTopStatus() {
    topStatus = TopStatus.hidden;
    notifyListeners();
  }

  /// Handle back online event
  void onBackOnline() async {
    topStatus = TopStatus.backOnline;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 500));
    if (hasNoDataToShow) {
      init(forceReload: true);
    } else {
      handleOnRefresh(isRefresh: false);
    }
  }

  @override
  Future<void> dispose() async {
    clearSocketListeners();
    _connectivitySubscription?.cancel();
    await _conversationRepo.close();
    super.dispose();
  }
}
