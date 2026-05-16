import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/responses/friend_with_fof_for_group_res.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/others/base_view_model.dart';

class ContactsViewModel extends BaseViewModel {
  final _dbService = locator<DatabaseService>();
  final _authService = locator<AuthService>();
  final log = CustomLogger(className: "CreateGroupChatViewModel");

  List<User> myFriends = [];

  ///
  FriendWithFriendsOfFriendsForGroupResponse? friendsResponse;

  // Merge lists and filter out duplicates
  List<User> mergedUsers = [];
  List<User> selectedUsers = [];
  Set<int> selectedUserIds = {};
  Set<int> userIds = {};

  bool isFriendsDataLoaded = false;
  List<User> alreadyMembers = [];
  List<User> respondantsUsers = [];

  ///
  ContactsViewModel(this.alreadyMembers) {
    getFriendsWithFof();
  }

  void addUser(User user, FriendsRelation relation) {
    if (!userIds.contains(user.id) &&
        (user.id != _authService.userProfile?.id)) {
      user.relation = relation;
      mergedUsers.add(user);
      userIds.add(user.id);
    }
    notifyListeners();
  }

  void getFriendsWithFof() async {
    setState(ViewState.busy);
    // try {
    friendsResponse = await _dbService.getFriendsAndFofForGroup();
    if (friendsResponse != null) {
      ///Add friends and friends of friends
      for (User friend in friendsResponse?.body?.friends ?? []) {
        if (friend.isbestFriend == "true") {
          addUser(friend, FriendsRelation.bestFriend);
        } else {
          addUser(friend, FriendsRelation.friend);
        }
      }
      for (User relation in friendsResponse!.body?.friendsOfFriends ?? []) {
        addUser(relation, FriendsRelation.friendOfFriend);
      }
      myFriends = mergedUsers;

      ///
      ///remove already existing users
      for (User user in alreadyMembers) {
        log.w(user.id);
        myFriends.removeWhere((element) => element.id == user.id);
      }
      log.d(userIds);
    }
    // } catch (e) {
    //   log.e("Exception caught in NewMessageViewModel/getFriends $e");
    // }
    isFriendsDataLoaded = true;
    setState(ViewState.idle);
  }

  void onSelecUser(User user) {
    log.d(user.id);
    if (selectedUserIds.contains(user.id)) {
      selectedUsers.removeWhere((element) => element.id == user.id);
      selectedUserIds.remove(user.id);
    } else {
      selectedUsers.add(user);
      selectedUserIds.add(user.id);
    }
    notifyListeners();
  }

  removeItem(user) {
    selectedUserIds.remove(user.id);
    selectedUsers.removeWhere((element) => element.id == user.id);
    notifyListeners();
  }

  void goToCreateGroupChatView() {}
  final List<User> searchResult = [];
  bool isSearchStarted = false;
  void onSearchTextChanged(String text) {
    searchResult.clear();
    if (text.isEmpty) {
      _resetSearch();
      return;
    }
    final lowercaseText = text.toLowerCase();
    searchResult.addAll(
      myFriends
          .where((friend) => _friendContainsSearchText(friend, lowercaseText)),
    );
    // print("@Seach Result ======> $_searchResult");
    _setSearchStarted(true);
  }

  bool _friendContainsSearchText(User friend, String searchText) {
    final firstName = friend.firstName?.toLowerCase();
    final lastName = friend.lastName?.toLowerCase();

    // print("user ======> $firstName $lastName");

    bool isContain = (firstName ?? "").contains(searchText) ||
        (lastName ?? "").contains(searchText);
    // print("contain ======> $isContain");
    return isContain;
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
