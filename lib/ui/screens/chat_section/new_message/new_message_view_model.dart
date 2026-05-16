import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/models/responses/friends_with_fof_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';

import '../../../../core/models/other_models/user_profile_model.dart';

class NewMessageViewModel extends BaseViewModel {
  final _dbService = locator<DatabaseService>();
  final _authService = locator<AuthService>();
  final log = CustomLogger(className: "NewMessageViewModel");

  List<User> myFriends = [];
  bool isFriendsDataLoaded = false;
  final List<User> _searchResult = [];
  bool isSearchStarted = false;
  List<User> get searchResult => _searchResult;
  FriendsWithFofResponse? friendsResponse;

  // Merge lists and filter out duplicates
  List<User> mergedUsers = [];
  Set<int> userIds = {};

  NewMessageViewModel() {
    getFriendsWithFof();
  }

  void getFriendsWithFof() async {
    try {
      // Fetch friends and friends of friends data
      friendsResponse = await _dbService.getFriendsAndFof();

      if (friendsResponse?.success ?? false) {
        if (friendsResponse != null) {
          _processFriends(friendsResponse!.body.friends);
          _processFriendsOfFriends(friendsResponse!.body.friendsOfFriends);
          myFriends = mergedUsers;
        }
      }
    } catch (e) {
      log.e("Exception caught in NewMessageViewModel/getFriends $e");
    }

    isFriendsDataLoaded = true;
    notifyListeners();
  }

  void _processFriends(List<Friends> friends) {
    for (var friend in friends) {
      _addUserIfNotNull(
          friend.target,
          friend.isBestFriend
              ? FriendsRelation.bestFriend
              : FriendsRelation.friend);
      _addUserIfNotNull(
          friend.source,
          friend.isBestFriend
              ? FriendsRelation.bestFriend
              : FriendsRelation.friend);
    }
  }

  void _processFriendsOfFriends(List<FriendsOfFriends> fof) {
    for (var relation in fof) {
      _addUserIfNotNull(relation.source, FriendsRelation.friendOfFriend);
      _addUserIfNotNull(relation.target, FriendsRelation.friendOfFriend);
    }
  }

  void _addUserIfNotNull(dynamic user, FriendsRelation relationType) {
    if (user != null) {
      addUser(user, relationType);
    }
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

  void onSearchTextChanged(String text) {
    _searchResult.clear();
    if (text.isEmpty) {
      _resetSearch();
      return;
    }
    final lowercaseText = text.toLowerCase();
    _searchResult.addAll(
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
