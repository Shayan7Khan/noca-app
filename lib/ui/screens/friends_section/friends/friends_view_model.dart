import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/body/accept_friend_request_body.dart';
import 'package:noca/core/models/body/reject_body.dart';
import 'package:noca/core/models/other_models/friends_model.dart';
import 'package:noca/core/models/other_models/friends_request_model.dart';
import 'package:noca/core/models/responses/accept_friend_req_res.dart';
import 'package:noca/core/models/responses/best_friend_response.dart';
import 'package:noca/core/models/responses/friends_and_request_response.dart';
import 'package:noca/core/models/responses/unfriend_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/repo/friends_repository/friends_repository.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/connectivity_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/dialogs/friend_request_validation_dialog.dart';
import 'package:noca/core/enums/top_status.dart';

// T0d0: Resolve linter issues (camelCase and spellings)

class FriendsViewModel extends BaseViewModel {
  Logger log = CustomLogger(className: 'FriendsViewModel');

  final DatabaseService _dbService = locator<DatabaseService>();
  final FriendsRepository _friendsRepository = locator<FriendsRepository>();
  final ConnectivityService _connectivity = locator<ConnectivityService>();

  /// Stream subscription for connectivity changes
  StreamSubscription<bool>? _connectivitySubscription;

  late TabController tabController;
  late ScrollController? scrollViewController;
  TextEditingController requestValidationTextCntrl = TextEditingController();

  FriendsResponse? friendsResponse;
  ApprovalResponse? approvalResponse;
  AcceptFriendRequestBody acceptBody = AcceptFriendRequestBody();
  RejectBody rejectBody = RejectBody();

  List<FriendsModel> bestFriendList = [];

  ///
  List<FriendsModel> friendsList = [];

  ///
  List<FriendRequest> friendRequestList = [];

  bool numberDoesntMatch = false;
  bool isFriendsDataLoaded = false;
  bool isScrolled = false;
  bool noBestFriends = false;
  bool isAcceptingRequest = false;
  bool hasDataFromCache = false;
  bool isOffline = false;
  bool hasNoDataToShow = false;
  TopStatus topStatus = TopStatus.hidden;

  int tabIndex = 0;
  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;
  int reportItemId = -1;

  String postReportText = "";

  late BuildContext context;
  late TickerProvider tickerProvider;

  //T0d0: What is this? Please rename it to a better name e.g tickerProvider
  FriendsViewModel(this.tickerProvider, this.tabIndex, this.context) {
    // Try to load cache synchronously in constructor for instant display
    _syncLoadCache();

    ///tab
    initializeTabController();

    ///scroll
    initializeScrollController();

    // Initialize async data loading
    init();
  }

  /// Sync read of cache to avoid shimmers on first build
  void _syncLoadCache() {
    final syncCache = _friendsRepository.getCachedFriendsSync();
    if (syncCache != null &&
        (syncCache.friendsList.isNotEmpty ||
            syncCache.bestFriendList.isNotEmpty ||
            syncCache.friendRequestList.isNotEmpty)) {
      friendsList = List.from(syncCache.friendsList);
      bestFriendList = List.from(syncCache.bestFriendList);
      friendRequestList = List.from(syncCache.friendRequestList);
      hasDataFromCache = true;
      isFriendsDataLoaded = true;
      isOffline = !syncCache.isConnected;
      log.d(
          'CONSTRUCTOR: Instant cache load ${friendsList.length} friends, ${bestFriendList.length} best friends, ${friendRequestList.length} requests');
    } else {
      // Even if no cache, mark as loaded to avoid unnecessary shimmers
      isFriendsDataLoaded = false;
    }
  }

  /// Resets everything in memory (debug testing or logout)
  void clearLocalData() {
    friendsList.clear();
    bestFriendList.clear();
    friendRequestList.clear();
    isFriendsDataLoaded = false;
    hasDataFromCache = false;
    hasNoDataToShow = false;
    notifyListeners();
  }

  void initializeTabController() {
    tabController =
        TabController(length: 2, vsync: tickerProvider, initialIndex: tabIndex);
    tabController.addListener(_handleTabController);
  }

  void initializeScrollController() {
    scrollViewController = ScrollController();
    notifyListeners();
  }

  void _handleTabController() {
    _currentTabIndex = tabController.index;
    notifyListeners();
  }

  void scrollListener() {
    notifyListeners();
  }

  /// Initialize friends data loading
  init({bool forceReload = false}) async {
    // Ensure repository is initialized (box is open) before async work
    await _friendsRepository.ensureInitialized();

    if (forceReload) {
      clearLocalData();
    }

    // If we already have data from sync cache, trigger a background refresh
    if (isFriendsDataLoaded &&
        (friendsList.isNotEmpty ||
            bestFriendList.isNotEmpty ||
            friendRequestList.isNotEmpty)) {
      log.d('Cache already loaded in constructor - skipping reinit');
      _setupConnectivityListener();

      // Check connectivity status
      final isConnected = await _connectivity.checkConnection();
      isOffline = !isConnected;

      if (isConnected) {
        log.d('Online - triggering background refresh with status bar');
        refreshFriends();
      } else {
        showOffline();
      }
      return;
    }

    // Load cached data if not already loaded sync
    final cachedResult = await _friendsRepository.getCachedFriends();
    isOffline = !cachedResult.isConnected;

    if (cachedResult.friendsList.isNotEmpty ||
        cachedResult.bestFriendList.isNotEmpty ||
        cachedResult.friendRequestList.isNotEmpty) {
      friendsList = cachedResult.friendsList;
      bestFriendList = cachedResult.bestFriendList;
      friendRequestList = cachedResult.friendRequestList;
      hasDataFromCache = true;
      isFriendsDataLoaded = true;

      log.d('Loaded ${friendsList.length} friends from cache');
      notifyListeners();

      _setupConnectivityListener();

      if (!isOffline) {
        // Online: trigger background refresh with status bar
        log.d(
            'Online with cache - triggering background refresh with status bar');
        refreshFriends();
      } else {
        showOffline();
      }
    } else {
      // No cache available
      _setupConnectivityListener();
      if (!isOffline) {
        hasNoDataToShow = false;
        // Show shimmers and loading bar for initial fresh fetch
        showLoading();
        isFriendsDataLoaded = false;
        notifyListeners();
        // Increased delay to ensure UI renders shimmers
        await Future.delayed(const Duration(milliseconds: 200));
        fetchFriendsAndRequests(isRefresh: false);
      } else {
        hasNoDataToShow = true;
        isFriendsDataLoaded = true;
        notifyListeners();
      }
    }
  }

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
        }
        notifyListeners();
      },
    );
  }

  Future<void> refreshFriends() async {
    showLoading();
    if (friendsList.isEmpty &&
        bestFriendList.isEmpty &&
        friendRequestList.isEmpty) {
      isFriendsDataLoaded = false;
      notifyListeners();
      // Small delay to let UI render shimmers
      await Future.delayed(const Duration(milliseconds: 200));
    }
    await fetchFriendsAndRequests(isRefresh: false);
  }

  Future<void> fetchFriendsAndRequests({bool isRefresh = true}) async {
    showLoading();
    if (isRefresh) {
      if (friendsList.isEmpty &&
          bestFriendList.isEmpty &&
          friendRequestList.isEmpty) {
        isFriendsDataLoaded = false;
      }
    }
    notifyListeners();

    // Check connectivity
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      log.d('fetchFriendsAndRequests, No internet connection');
      isOffline = true;
      showOffline();
      isFriendsDataLoaded = true;
      // Do not hideTopStatus here, showOffline handles its own dismissal
      notifyListeners();
      return;
    }

    try {
      final result = await _friendsRepository.getFriends();

      if (result.success) {
        friendsList = result.friendsList;
        bestFriendList = result.bestFriendList;
        friendRequestList = result.friendRequestList;
        isFriendsDataLoaded = true;
        isOffline = false;
        hasNoDataToShow = false;

        log.w("friends data length ${friendsList.length}");

        // Update cache through repository
      } else {
        log.e('Failed to fetch friends: ${result.errorMessage}');
        showOffline();
      }
    } catch (e, s) {
      log.e('@FriendsViewModel fetchFriendsAndRequests exception $e');
      log.e(s);

      // Check if error is due to connectivity
      final stillConnected = await _connectivity.checkConnection();
      if (!stillConnected) {
        isOffline = true;
        showOffline();
      }
    }

    isFriendsDataLoaded = true;
    hideTopStatus();
    notifyListeners();
  }

  void friendsDataLoaded(value) {
    isFriendsDataLoaded = value;
    notifyListeners();
  }

  Future<void> unFriendUser(int id) async {
    // Check connectivity before making API call
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      showOffline();
      return;
    }

    setState(ViewState.busy);
    try {
      final UnfriendResponse response = await _dbService.unFriendUser(id);
      if (response.success) {
        // getUnfriendSuccessfulDialog();
        GoRouter.of(context).push("/error_dialog", extra: {
          "title": "User removed from friends",
          "subTitle":
              "You have successfully unfriend this user. They will no longer appear in your friends list.",
          "icon": "$kFriendsUrl/user_remove.png",
          "okButtonText": "Ok",
          "cancelButtonText": "No",
          "isIncludeCancelButton": false,
          "onPressed": () {
            // GoRouter.of(context).pop();
            GoRouter.of(context)
                .go(AppRoutes.friendsPath, extra: {"tabIndex": 0});
          }
        });
        fetchFriendsAndRequests();
      } else {
        getErrorDialog("Unfriend", response.body ?? "");
      }
    } catch (e) {
      log.d("Exception in FriendsViewModel unFriend");
      log.d(e);
    }
    setState(ViewState.idle);
  }

  Future<void> toggleBestFriend(int id) async {
    // Check connectivity before making API call
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      showOffline();
      return;
    }

    setState(ViewState.busy);
    try {
      BestFriendResponse response = await _dbService.bestFriend(id);
      log.w(response.body?.message);
      if (response.success) {
        int index = getFriendsIndex(id);
        if (index != -1) {
          friendsList[index].isBestFriend =
              !(friendsList[index].isBestFriend ?? false);
          // getFriendshipDialog(index, response);
          Fluttertoast.showToast(
            msg: response.body?.message ?? "",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            timeInSecForIosWeb: 1,
            backgroundColor: kPrimaryColor,
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
        fetchFriendsAndRequests();
      }
      log.d(response);
    } catch (e) {
      log.e("Exception FriendsViewModel/addAsBestFriend");
      log.e(e);
    }
    setState(ViewState.idle);
  }

  int getFriendsIndex(int id) {
    var index = (friendsList).indexWhere((element) => element.id == id);
    return index;
  }

  void selectReportItem(int index, String title) {
    reportItemId = index;
    postReportText = title;
    notifyListeners();
  }

  Future<void> reportUser(int userId) async {
    // Check connectivity before making API call
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      showOffline();
      return;
    }

    setState(ViewState.busy);
    try {
      final response =
          await _dbService.reportUser(userId, reason: postReportText);
      if (response.success) {
        // getReportDialog(response);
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
      }
    } catch (e) {
      log.e("Exception in report user $e");
    }
    setState(ViewState.idle);
  }

  Future<void> acceptFriendRequest(int userId) async {
    // Check connectivity before making API call
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      showOffline();
      return;
    }

    acceptWithStatus(userId, "Approved");
    numberDoesntMatch = false;
    notifyListeners();

    try {
      approvalResponse = await _dbService.acceptFriendRequest(acceptBody);
      if (approvalResponse != null) {
        if (approvalResponse!.success) {
          Fluttertoast.showToast(
            msg: ' Request Accepted Successfully!',
            toastLength: Toast.LENGTH_SHORT, // Duration: short or long
            gravity: ToastGravity.BOTTOM, // Position of the toast
            backgroundColor: kPrimaryColor,
            textColor: Colors.white,
            fontSize: 14.0,
          );
          GoRouter.of(context).pop();
          // approvalSuccessDialog(
          //     kRequestAccepted, approvalResponse?.approval?.message ?? "");
          acceptBody = AcceptFriendRequestBody();
          refreshFriends();
        } else {
          numberDoesntMatch = true;
          isnumberMismatch = true;
          log.w("isnumberMismatch $isnumberMismatch");
          notifyListeners();
          // getErrorDialog("Friend Request", approvalResponse?.error ?? "");
        }
      }
    } catch (error, stackTrace) {
      log.e('@FriendsViewModel acceptFriendRequest exception $error');
      log.e(stackTrace);
    }
    notifyListeners();
  }

  updateStatusLoading(val) {
    isAcceptingRequest = val;
    notifyListeners();
  }

  showRejectConfirmationDialogue(dynamic fkSourceId) {
    GoRouter.of(context).push("/error_dialog", extra: {
      "title": "Reject Friend Request",
      "subTitle":
          "Are you sure you want to Reject Friend Request? This action can not be undone.",
      "icon": "$kFriendsUrl/warning1.png",
      "okButtonText": "Yes",
      "cancelButtonText": "No",
      "onPressed": () {
        rejectFriendRequest(fkSourceId);
      }
    });
  }

  Future<void> rejectFriendRequest(int userId) async {
    // Check connectivity before making API call
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      showOffline();
      return;
    }

    rejectWithStatus(userId, kRejectedText);
    setState(ViewState.busy);
    try {
      approvalResponse = await _dbService.rejectFriendRequest(rejectBody);
      if (approvalResponse != null) {
        if (approvalResponse!.success) {
          fetchFriendsAndRequests();
          approvalSuccessDialog(
              kRequestRejected, approvalResponse?.approval?.message ?? "");
          acceptBody = AcceptFriendRequestBody();
        } else {
          getErrorDialog("Request Reject", approvalResponse?.error ?? "");
        }
      }
    } catch (error, stackTrace) {
      log.e('@FriendsViewModel rejectFriendRequest exception $error');
      log.e(stackTrace);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  /// Validates if the friends list or friend requests are available and not empty.
  ///
  /// This method checks the `friendsResponse` to determine if it is not null and has been
  /// marked as successful. It returns `true` if either the friends list or the friend
  /// request list within the `friendsResponse` is not empty, indicating that there are
  /// friends or friend requests present. Otherwise, it returns `false`.
  bool validateFriendList() {
    return (friendsResponse?.success ?? false);
  }

  void filterBestFriendsAndFriends() {
    List<FriendsModel> friends =
        friendsResponse?.friendsAndRequests?.friendsList ?? [];
    List<FriendRequest> requests =
        friendsResponse?.friendsAndRequests?.friendRequest ?? [];

    ///assign to local
    friendsList = friends;
    friendRequestList = requests;
    log.w("friendsReequestList ${friendRequestList.length}");

    ///
    ///filter best friends
    bestFriendList.clear();
    for (var friend in friends) {
      if (friend.isBestFriend ?? false) {
        bestFriendList.add(friend);
      }
    }

    notifyListeners();
  }

  void rejectWithStatus(userId, status) {
    rejectBody.status = status;
    rejectBody.fkTargetId = userId;
    notifyListeners();
  }

  void acceptWithStatus(userId, status) {
    acceptBody.status = status;
    acceptBody.fkTargetId = userId;
    notifyListeners();
  }

  void getFriendshipDialog(int index, BestFriendResponse response) {
    if (friendsList[index].isBestFriend ?? false) {
      GoRouter.of(context).push("/error_dialog", extra: {
        "title": "Best friend status granted",
        "subTitle": kAddedAsBestFriend,
        "icon": "$kFriendsUrl/best_friend_status.png",
        "okButtonText": "Ok",
        "cancelButtonText": "No",
        "isIncludeCancelButton": false,
        "onPressed": () {}
      });
    } else {
      GoRouter.of(context).push("/error_dialog", extra: {
        "title": "Status changed to friend",
        "subTitle":
            "This user's status has been downgraded from best friend to friend. they now be highlighted as friend.",
        "icon": "$kFriendsUrl/friend_status.png",
        "okButtonText": "Ok",
        "cancelButtonText": "No",
        "isIncludeCancelButton": false,
        "onPressed": () {}
      });
    }
  }

  void approvalSuccessDialog(String title, String msg) {
    GoRouter.of(context).push("/responseDialog", extra: {
      'title': title,
      'subTitle': msg,
      'imageUrl': kCompleteImage,
      'buttonText': 'Review Friends List',
      'onPressed': () {
        GoRouter.of(context).pop();
        tabController.animateTo(0);
        refreshFriends();
      },
      'isLottie': false
    });
  }

  void navigateToFeedView() {
    GoRouter.of(context).go(AppRoutes.feedPath);
  }

  void getErrorDialog(String title, String error) {
    GoRouter.of(context).push("/responseDialog", extra: {
      'title': title,
      'subTitle': error,
      'imageUrl': kLottieFailure,
      'buttonText': "Ok",
      'onPressed': () {
        GoRouter.of(context).pop();
      },
      'isLottie': true
    });
  }

  void getUnfriendSuccessfulDialog() {
    GoRouter.of(context).push("/responseDialog", extra: {
      'title': "Unfriend ",
      'subTitle': "Unfriend Successful",
      'imageUrl': kLottieSuccess,
      'buttonText': "Ok",
      'onPressed': () => GoRouter.of(context).pop(),
      'isLottie': true
    });
  }

  void getReportDialog(response) {
    GoRouter.of(context).push("/responseDialog", extra: {
      'title': "Report",
      'subTitle': response['body'],
      'imageUrl': kLottieSuccess,
      'buttonText': "Ok",
      'onPressed': () => GoRouter.of(context).pop(),
      'isLottie': true
    });
  }

  void showLoading() {
    topStatus = TopStatus.loading;
    notifyListeners();
  }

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

  void hideTopStatus() {
    topStatus = TopStatus.hidden;
    notifyListeners();
  }

  void onBackOnline() async {
    topStatus = TopStatus.backOnline;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 500));
    if (hasNoDataToShow) {
      init(forceReload: true);
    } else {
      refreshFriends();
    }
  }

  @override
  void dispose() {
    tabController.dispose();
    _connectivitySubscription?.cancel();
    if (scrollViewController != null) {
      scrollViewController?.dispose();
    }
    super.dispose();
  }
}
