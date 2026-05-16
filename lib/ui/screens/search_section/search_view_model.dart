import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/body/friend_body.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/models/responses/create_group_response.dart';
import 'package:noca/core/models/responses/search_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/dialogs/auth_dialog.dart';
import 'package:logger/logger.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/extensions/bool.extension.core.dart';

class SearchViewModel extends BaseViewModel {
  ///log
  Logger log = CustomLogger(className: 'Search view model');

  ///services
  final DatabaseService _dbService = locator<DatabaseService>();
  final AuthService _authService = locator<AuthService>();

  ///objects
  final AddFriendBody addFriendBody = AddFriendBody();

  ///controllers
  TextEditingController textFieldController = TextEditingController();
  late TabController _tabController;
  TabController get tabController => _tabController;

  ///keys
  // final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  ///responses
  SearchResponse? searchResults;

  ///node
  FocusNode searchFieldFocusNode = FocusNode();

  ///int
  int page = 0;
  int selectedFilterIndex = 1;
  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  ///bool
  bool dataLoaded = false;

  ///List
  List<Users> users = [];
  List<PostModel> posts = [];
  List<PostModel> events = [];

  bool isPostSearchEmpty() => (posts.isEmpty);
  bool isUserSearchEmpty() => (users.isEmpty);
  bool isEventSearchEmpty() => (events.isEmpty);

  bool isCurrentTabIndexZero() => (currentTabIndex == 0);
  bool isCurrentTabIndexOne() => (currentTabIndex == 1);
  bool isCurrentTabIndexTwo() => (currentTabIndex == 2);
  bool isCurrentTabIndexThree() => (currentTabIndex == 3);

  late BuildContext context;

  ///constructor
  SearchViewModel(
      TickerProviderStateMixin tickerProviderStateMixin, this.context) {
    _tabController = TabController(
        length: 4, vsync: tickerProviderStateMixin, initialIndex: 0);
    _tabController.addListener(_handleTabController);

    ///focus text field
    requestSearchFieldFocus();
    notifyListeners();
  }

  bool isCurrentUserPost(int index) {
    return posts[index].fkUserId == _authService.userProfile?.id;
  }

  navigateToGroupChatScreen(int? groupId) async {
    ///group chat screen
    await GoRouter.of(context).push(
        "${AppRoutes.conversationPath}${AppRoutes.groupChatPath}",
        extra: {"groupId": groupId, 'group': null});
  }

  Future<void> navigateToChatScreenIfPossible(int index) async {
    log.w("navigateToChatScreenIfPossible");
    if (isUserAvailable(index)) {
      log.w("USER Available");

      ///
      await GoRouter.of(context).push(
          "${AppRoutes.conversationPath}${AppRoutes.chatPath}",
          extra: {"user": ChatUser.fromPostObj(posts[index], true)});
    } else {
      buildUserNotAvailableDialog();
    }
    notifyListeners();
  }

  isUserAvailable(index) {
    return posts[index].user.id != null;
  }

  buildUserNotAvailableDialog() {
    return showDialog(
        context: context,
        builder: (context) => AuthDialog(
              title: "User",
              message: "This user can't be reached at the moment.",
              onTap: () {},
            ));
  }

  Future<void> joinGroup(int groupId) async {
    setState(ViewState.busy);
    try {
      RequestResponse res = await _dbService.addMembersToGroup(
          groupId, [_authService.userProfile!.id],
          isResponse: true);
      if (res.success) {
        final newGroup = res.data['body']['group'];
        GroupModel group = GroupModel(
            id: newGroup['id'],
            groupName: newGroup['name'] ?? "",
            description: newGroup['description'] ?? '',
            adminId: newGroup['admin_id'],
            profilePicture: newGroup['profile_picture'] ?? '',
            updatedAt: newGroup['updatedAt'].toString(),
            createdAt: newGroup['createdAt'].toString());
        GoRouter.of(context).go(
          "${AppRoutes.conversationPath}${AppRoutes.groupChatPath}",
          extra: {"group": group},
        );
      }
    } catch (e) {
      log.e(e);
    }

    setState(ViewState.idle);
    notifyListeners();
  }

  ///handle tab controller when clicked or swiped
  void _handleTabController() {
    _currentTabIndex = tabController.index;
    notifyListeners();
    if (state == ViewState.idle) {
      Future.delayed(const Duration(milliseconds: 200), () {
        changeTabIndex(_currentTabIndex);
      });
    }
  }

  changeTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
    switch (_currentTabIndex) {
      case 0:
        performUserSearch();
        break;
      case 1:
        performUserSearch();
        break;
      case 2:
        performUserSearch();
        break;
      case 3:
        performUserSearch();
        break;
    }
  }

  getFilterType() {
    switch (currentTabIndex) {
      case 0:
        return "all";
      case 1:
        return "people";
      case 2:
        return "post";
      case 3:
        return "event";
    }
  }

  void performUserSearch() async {
    ///if text field is empty return
    if (textFieldController.text.isEmpty) return;
    String query = "";
    String search = textFieldController.text.trim();
    users.clear();
    posts.clear();

    ///
    String type = getFilterType();
    query = "type=$type&query=$search&page=$page";
    log.w(query);
    setState(ViewState.busy);
    try {
      searchResults = await _dbService.searchUser(query);
      if (searchResults != null) {
        if (searchResults?.success.isTrue ?? false) {
          users = searchResults?.search?.users ?? [];
          posts = searchResults?.search?.posts ?? [];
          events = searchResults?.search?.events ?? [];

          validateAndHandleUserSearchList();
        } else {
          showCustomErrorDialog();
        }
      }
    } catch (e, s) {
      log.e('@SearchViewModelSearchUser exception $e');
      log.e(s);
    }
    setDataLoaded(true);
    setState(ViewState.idle);
    notifyListeners();
  }

  setDataLoaded(bool load) {
    dataLoaded = load;
    notifyListeners();
  }

  ///check if search list is empty
  void requestSearchFieldFocus() {
    searchFieldFocusNode.requestFocus();
  }

  ///remove the current user from search list and focus
  void validateAndHandleUserSearchList() {
    if (isUserListEmpty()) {
      requestSearchFieldFocus();
    } else {
      ///hide current user
      removeCurrentUserFromSearchList();
      if (isUserListEmpty()) requestSearchFieldFocus();
    }
  }

  isUserListEmpty() {
    return searchResults!.search == null;
  }

  void deleteSpecificUser(Users user) {
    log.d("call specific");
    log.d(user.id);
    // users.removeWhere((element) => user.id == element.id);
    log.d(users.length);
    // searchResults!.search!.users = users;
    notifyListeners();
  }

  void showCustomErrorDialog() {
    showDialog(
        context: context,
        builder: (context) => AuthDialog(
            title: 'Search',
            message: getValidationErrorMessage(),
            onTap: () {}));
  }

  getValidationErrorMessage() {
    return searchResults!.error.validateNull;
  }

  ///hide myself in search
  void removeCurrentUserFromSearchList() {
    final userList = searchResults!.search!.users.validateNull;
    final currentUser = _authService.userProfile;
    for (var element in userList) {
      if (currentUser!.id == element.id) {
        userList.remove(element);
        return;
      }
    }

    notifyListeners();
  }

  ///toggle filter item
  void updateSelectedFilterIndex(int newIndex) {
    selectedFilterIndex = newIndex;
    notifyListeners();
  }

  clearSearch() {
    users.clear();
    posts.clear();
    textFieldController.clear();
    notifyListeners();
  }

  void toggleShowMore(PostModel event) {
    event.isShowMore = !event.isShowMore;
    notifyListeners();
  }

  Future<void> toggleInterested(PostModel event) async {
    event.isInterested = !(event.isInterested ?? false);
    notifyListeners();
    final response = await _dbService.toggleEvent(event.id ?? 0);
    if (response.success) {
      final userProfile = locator<AuthService>().userProfile;
      if (userProfile == null) return;
      final interestedUsers = event.interestedUsers;
      if (event.isInterested == true) {
        interestedUsers.add(TargetUser(
          id: userProfile.id,
          firstName: userProfile.firstName,
          lastName: userProfile.lastName,
          imageUrl: userProfile.imageUrl,
        ));
      } else {
        interestedUsers.removeWhere((item) => item.id == userProfile.id);
      }

      notifyListeners();
    }
  }

  /// Mark event as not interested
  Future<void> markEventAsNotInterested(PostModel event, String reason) async {
    try {
      setState(ViewState.busy);

      final response =
          await _dbService.markEventNotInterested(event.id ?? 0, reason);

      if (response.success) {
        // Remove the event from the events list
        searchResults?.search?.events.removeWhere((e) => e.id == event.id);
        notifyListeners();

        log.w("Event marked as not interested: ${response.body?.message}");
      } else {
        log.w(
            "Failed to mark event as not interested: ${response.body?.message ?? 'Unknown error'}");
      }
    } catch (e) {
      log.e("Exception in markEventAsNotInterested: $e");
    } finally {
      setState(ViewState.idle);
      notifyListeners();
    }
  }

  /// Get user's event preferences
  Future<void> getEventPreferences() async {
    try {
      setState(ViewState.busy);

      final response = await _dbService.getEventPreferences();

      if (response.success) {
        log.w(
            "Event preferences loaded: ${response.body?.totalCount ?? 0} preferences");
        // You can store the preferences here if needed for filtering
        // eventPreferences = response.data;
      } else {
        log.w("Failed to load event preferences: ${response.body?.message}");
      }
    } catch (e) {
      log.e("Exception in getEventPreferences: $e");
    } finally {
      setState(ViewState.idle);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
