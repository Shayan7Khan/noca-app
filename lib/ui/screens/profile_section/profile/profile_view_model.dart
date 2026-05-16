import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/top_status.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/connectivity_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/local_storage_service.dart';
import 'package:noca/core/services/notifications_service.dart';
import 'package:noca/core/repo/profile_repository/profile_repository.dart';
import 'package:noca/locator.dart';
import 'package:noca/core/extensions/list.extension.core.dart';

class ProfileViewModel extends BaseViewModel {
  ///logger instance
  final log = CustomLogger(className: "ProfileViewModel");

  ///scaffold key
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  ///services
  final DatabaseService _dbServices = locator<DatabaseService>();
  final localStorageService = locator<LocalStorageService>();
  final notificationsService = locator<NotificationsService>();
  final authService = locator<AuthService>();
  final _profileRepo = locator<ProfileRepository>();
  final ConnectivityService _connectivity = locator<ConnectivityService>();

  /// Stream subscription for connectivity changes
  StreamSubscription<bool>? _connectivitySubscription;

  ///tab controller
  late TabController tabController;

  ///scroll controller
  late ScrollController? scrollController;

  ///user object
  late User user;

  ///flag indicating if setting is enabled
  bool isSettingEnabled = false;

  ///current tab index (0=profile, 1=user info)
  int _currentTabIndex = 0;

  ///current index getter
  int get currentTabIndex => _currentTabIndex;

  ///flag indicating if profile data is loaded
  bool isProfileLoaded = false;

  ///
  bool innerBoxIsScrolled = false;
  late BuildContext context;

  /// Top status widget state
  TopStatus topStatus = TopStatus.hidden;
  bool isOffline = false;
  bool hasDataFromCache = false;
  bool hasNoDataToShow = false;

  ///
  final GlobalKey<RefreshIndicatorState> profileRefreshKey =
      GlobalKey<RefreshIndicatorState>();

  onRefresh() async {
    await setupUserProfile(isLoad: false);
    return true;
  }

  ///constructor
  ProfileViewModel(TickerProvider tickerProvider, this.context) {
    _initTabController(tickerProvider);
    _initScrollController();

    // Initialize user from repository cache
    initUser();
  }

  void initUser() async {
    // Get profile from cache first
    final cachedResult = _profileRepo.getCachedProfileSync();

    if (cachedResult != null && cachedResult.data != null) {
      log.w("user from cache ==> ${cachedResult.data}");
      user = cachedResult.data!;
      _sortUserPostsByDescendingOrder();
      isProfileLoaded = true;
      hasDataFromCache = true;
      notifyListeners();

      // Setup connectivity listener
      _setupConnectivityListener();

      // Check connectivity status
      final isConnected = await _connectivity.checkConnection();
      isOffline = !isConnected;

      if (isConnected) {
        // Then refresh from API in background
        setupUserProfile(isLoad: true);
      } else {
        showOffline();
      }
    } else {
      // No cache, fetch from API
      log.w("No cached user, fetching from API");

      // Setup connectivity listener
      _setupConnectivityListener();

      // Check connectivity
      final isConnected = await _connectivity.checkConnection();
      isOffline = !isConnected;

      if (isConnected) {
        showLoading();
        isProfileLoaded = false;
        notifyListeners();
        await Future.delayed(const Duration(milliseconds: 200));
        await setupUserProfile(isLoad: true);
      } else {
        hasNoDataToShow = true;
        isProfileLoaded = true;
        showOffline();
        notifyListeners();
      }
    }
  }

  onRefreshed() async {
    await Future.delayed(const Duration(seconds: 1));
    await setupUserProfile(isLoad: true);
    return true;
  }

  void _initTabController(TickerProvider tickerProvider) {
    tabController =
        TabController(length: 2, vsync: tickerProvider, initialIndex: 0);
    tabController.addListener(_handleTabController);
    notifyListeners();
  }

  /// Initializes the scroll controller
  void _initScrollController() {
    scrollController = ScrollController();
    notifyListeners();
  }

  ///handle tab controller when clicked or swiped
  void _handleTabController() {
    _currentTabIndex = tabController.index;
    notifyListeners();
  }

  ///set up basic profile data
  Future<void> setupUserProfile({bool isLoad = false}) async {
    log.w("setupUserProfile");

    // Check connectivity before fetching
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      log.d("setupUserProfile - No internet connection");
      isOffline = true;
      showOffline();
      if (isLoad) {
        setState(ViewState.idle);
      }
      notifyListeners();
      return;
    }

    if (isLoad) {
      showLoading();
      setState(ViewState.busy);
    }

    // Use ProfileRepository to fetch profile
    final result = await _profileRepo.getProfile(forceRefresh: isLoad);

    if (result.success && result.data != null) {
      user = result.data!;
      _sortUserPostsByDescendingOrder();
      isProfileLoaded = true;
      hasDataFromCache = false;
      isOffline = false;
      hasNoDataToShow = false;
      log.d('Profile loaded from ${result.source}');
    } else {
      log.w('Failed to load profile: ${result.errorMessage}');
      // If we don't have a user yet, try quick cache access
      if (!isProfileLoaded) {
        final cachedUser = authService.userProfile;
        if (cachedUser != null) {
          user = cachedUser;
          _sortUserPostsByDescendingOrder();
          isProfileLoaded = true;
        }
      }
    }

    if (isLoad) {
      setState(ViewState.idle);
      hideTopStatus();
    }

    notifyListeners();
  }

  ///sort user posts in descending order based on update time
  void _sortUserPostsByDescendingOrder() {
    // Ensure user.posts is not null
    user.posts = user.posts.validateNull;

    // Sort posts by descending order of createdAt
    (user.posts ?? []).sort((a, b) {
      // Parse the createdAt dates
      DateTime dateA = DateFormat("dd MMM, yy hh:mm:ss a").parse(a.createdAt!);
      DateTime dateB = DateFormat("dd MMM, yy hh:mm:ss a").parse(b.createdAt!);

      // Compare in descending order
      return dateB.compareTo(dateA);
    });

    // Remove archived posts
    user.posts?.removeWhere((element) => element.isArchived == true);

    // Notify listeners
    notifyListeners();
  }

  ///delete own post
  Future<void> deletePost(int id) async {
    setState(ViewState.busy);
    try {
      final res = await _dbServices.deletePost(id);
      if (res.success) {
        (user.posts ?? []).removeWhere((element) => element.id == id);
        GoRouter.of(context).push("/error_dialog", extra: {
          "title": "Post delete successfully",
          "subTitle":
              "You have successfully deleted your post. It will no longer appear in your feed or be visible to others.",
          "icon": "$kFeedUrl/post_deleted.png",
          "okButtonText": "Ok",
          "cancelButtonText": "No",
          "isIncludeCancelButton": false,
          "onPressed": () {}
        });
        setupUserProfile(isLoad: true);
      }
    } catch (error, stackTrace) {
      log.e("Exception caught in deletePost $error");
      log.e(stackTrace);
    }
    setState(ViewState.idle);
    notifyListeners();
    setupUserProfile();
  }
//archive posts

  Future<void> archivePost(int id) async {
    setState(ViewState.busy);
    try {
      final RequestResponse response = await _dbServices.archivePost(id);
      if (response.success) {
        (user.posts ?? []).removeWhere((element) => element.id == id);
        Fluttertoast.showToast(
          msg: response.data['body'],
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: kPrimaryColor,
          textColor: Colors.white,
          fontSize: 14.0,
        );
        setupUserProfile(isLoad: true);
      }
    } catch (e) {
      log.e(e);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  void resetNotificationCounter() {
    localStorageService.setNotificationsCount = 0;
    //notify in provider
    notificationCounterValueNotifier = ValueNotifier(0);
    // ignore: invalid_use_of_protected_member
    notificationCounterValueNotifier.notifyListeners();
    notifyListeners();
  }

  getRequestSuccessDialogue(String desc, String title) {
    GoRouter.of(context).push("/responseDialog", extra: {
      "title": title,
      "subTitle": desc,
      "imageUrl": kLottieSuccess,
      "buttonText": "Ok",
      "onPressed": () => GoRouter.of(context).pop(),
      'isLottie': true,
    });
  }

  void routeToEditScreen() async {
    User? user = await GoRouter.of(context)
        .push("${AppRoutes.profilePath}${AppRoutes.editProfilePath}") as User?;

    log.w("@get user");
    log.w(user?.firstName);

    setupUserProfile();
    notifyListeners();
  }

  /// Clear local data for testing
  void clearLocalData() {
    isProfileLoaded = false;
    hasDataFromCache = false;
    hasNoDataToShow = false;
    notifyListeners();
  }

  /// Setup connectivity listener
  void _setupConnectivityListener() {
    _connectivitySubscription = _connectivity.connectionStream.listen(
      (isConnected) {
        log.d('=== CONNECTIVITY CHANGE ===');
        log.d('isConnected: $isConnected');
        log.d('wasOffline (before): $isOffline');

        final wasOffline = isOffline;
        isOffline = !isConnected;

        log.d('isOffline (after): $isOffline');
        log.d('wasOffline: $wasOffline');

        if (!isConnected) {
          log.d('ACTION: Going offline - calling showOffline()');
          showOffline();
        } else if (wasOffline) {
          log.d('ACTION: Back online - calling onBackOnline()');
          onBackOnline();
        } else {
          log.d('ACTION: Already online - calling hideTopStatus()');
          hideTopStatus();
        }

        notifyListeners();
      },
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
    log.d('=== ON BACK ONLINE CALLED ===');
    log.d('Setting topStatus to backOnline');
    topStatus = TopStatus.backOnline;
    notifyListeners();

    log.d('Waiting 2 seconds for visibility...');
    await Future.delayed(const Duration(seconds: 2));

    if (hasNoDataToShow) {
      log.d('hasNoDataToShow is true - calling initUser()');
      initUser();
    } else {
      log.d('hasNoDataToShow is false - calling setupUserProfile()');
      setupUserProfile(isLoad: true);
    }
  }

  @override
  void dispose() {
    tabController.dispose();
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
