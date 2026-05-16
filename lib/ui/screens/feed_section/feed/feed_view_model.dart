import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/enums/top_status.dart';
import 'package:noca/core/enums/sorting_options.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/models/responses/create_group_response.dart';
import 'package:noca/core/models/responses/maps_api_response/place_address.dart';
import 'package:noca/core/models/responses/maps_api_response/places_response.dart';
import 'package:noca/core/models/responses/post_responses.dart';
import 'package:noca/core/models/responses/post_type_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/repo/feed_repository/feed_repository.dart';
import 'package:noca/core/repo/profile_repository/profile_repository.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/chat_services.dart';
import 'package:noca/core/services/connectivity_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/location_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/dialogs/auth_dialog.dart';
import 'package:noca/ui/custom_widgets/other/connectivity_snackbar.dart';

class FeedViewModel extends BaseViewModel {
  ///log
  Logger log = CustomLogger(className: 'FeedViewModel');
  final _locationService = LocationService();
  PlaceApiResponse? placeApiResponse;
  bool isLocationSearched = false;
  //socket object here
  ChatService chatService = locator<ChatService>();

  /// Repository for profile data
  final ProfileRepository _profileRepository = locator<ProfileRepository>();

  /// Repository for feed data
  final FeedRepository _feedRepository = locator<FeedRepository>();

  /// Connectivity service for checking internet status
  final ConnectivityService _connectivity = locator<ConnectivityService>();

  /// Stream subscription for connectivity changes
  StreamSubscription<bool>? _connectivitySubscription;

  ///services
  final _dbService = locator<DatabaseService>();
  final authService = locator<AuthService>();
  final userProfile = locator<AuthService>().userProfile;

  ///keys
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  ///controllers
  ScrollController scrollController = ScrollController();
  TextEditingController searchController = TextEditingController();

  ///int
  int postLoadingIndex = 0;
  int selectedFilterIndex = 0;
  int reportItemId = -1;
  static int selectedReportItem = 0;
  String selectedRadius = '';

  ///response
  late PostResponse postResponse;

  //status
  TopStatus topStatus = TopStatus.hidden;

  ///bool
  bool isPostDataLoaded = false;
  bool isLoadingMorePosts = false;
  bool isGroupExists = false;
  bool isSelected = false;
  bool isShowMore = false;
  bool hasDataFromCache = false;
  bool isOffline = false;
  bool hasNoDataToShow = false;
  bool isRefreshing = false;

  ///string
  String visibleTo = 'Friends Only';
  String postReportText = "";
  String sort = '';

  ///double
  double? selectedLocationLatitude;
  double? selectedLocationLongitude;
  String? searchLocationText;

  ///objects
  ///user object with empty lists
  User? user;
  late BuildContext context;
  List<String> selectedPostTypeFilter = [];
  List<PostTypeModel> postTypeOptions = [];

  List<Map<String, dynamic>> relationTypeOptions = [
    {'label': 'Best Friends', 'relation': "bestFriends"},
    {'label': 'Friends', 'relation': "friends"},
    {'label': 'Friends of Friends', 'relation': "friendsOfFriends"},
  ];

  List<String> selectedRelationType = [];
  List<int> selectedOptions = [];
  List<String> selectedFriendtype = [];

  SortingOption? selectedSortOption = SortingOption.nearestFirst;
  late PostFiltersModel postModel;
  List<TargetUser> interestedUsers = [];

  List<PostModel> feedList = [];

  GroupModel? postGroup;

  TextEditingController radiusController = TextEditingController();

  ///constructor
  FeedViewModel(this.context) {
    _syncLoadCache();
    init();
  }

  void _syncLoadCache() {
    final syncCache = _feedRepository.getCachedFeedSync();
    if (syncCache != null &&
        syncCache.data != null &&
        syncCache.data!.posts.isNotEmpty) {
      feedList = List.from(syncCache.data!.posts);
      postTypeOptions = List.from(syncCache.data!.postTypes);
      hasDataFromCache = true;
      isPostDataLoaded = true;
      hasNoDataToShow = false;
      isOffline = !syncCache.isConnected;
      log.d('CONSTRUCTOR: Instant cache load - ${feedList.length} posts');
    } else {
      isPostDataLoaded = false;
      hasNoDataToShow = false;
    }
  }

  /// Resets everything in memory (debug testing or logout)
  void clearLocalData() {
    feedList.clear();
    postTypeOptions.clear();
    isPostDataLoaded = false;
    hasDataFromCache = false;
    hasNoDataToShow = false;
    postLoadingIndex = 0;
    notifyListeners();
  }

  init({bool forceReload = false}) async {
    if (forceReload) {
      clearLocalData();
    }
    _initializeUser();

    // prevents shimmers from showing even when online
    if (!forceReload && isPostDataLoaded && feedList.isNotEmpty) {
      log.d('Cache already loaded in constructor - skipping reinit');
      _setupConnectivityListener();

      // Check connectivity status
      final isConnected = await _connectivity.checkConnection();
      isOffline = !isConnected;

      if (isConnected) {
        log.d('Online with cache - triggering silent background refresh');
        refreshFeed();
      } else {
        showOffline();
      }
      return;
    }

    // If constructor didn't load cache, try sync cache again
    final syncCache = _feedRepository.getCachedFeedSync();

    if (syncCache != null &&
        syncCache.data != null &&
        syncCache.data!.posts.isNotEmpty) {
      // show cache immediately
      feedList = syncCache.data!.posts;
      postTypeOptions = syncCache.data!.postTypes;
      hasDataFromCache = true;
      isPostDataLoaded = true;
      hasNoDataToShow = false;
      isOffline = !syncCache.isConnected;

      log.d('INIT: Showing ${feedList.length} posts from sync cache!');
      notifyListeners();

      // Setup connectivity and refresh in background
      _setupConnectivityListener();

      if (!isOffline) {
        // Online.... trigger silent background refresh
        log.d('Online with cache - triggering silent background refresh');
        refreshFeed();
      } else {
        showOffline();
      }
    } else {
      // No sync cache available, fall back to async loading
      log.d('No sync cache, loading async...');
      _setupConnectivityListener();
      await _loadCachedDataFirst();

      if (hasDataFromCache && feedList.isNotEmpty) {
        log.d('Cache found with ${feedList.length} posts');

        if (!isOffline) {
          log.d('Online with cache - triggering silent background refresh');
          refreshFeed();
        } else {
          showOffline();
        }
      } else {
        if (isOffline) {
          log.d('No cache and offline - will show No Internet widget');
          showOffline();
        } else {
          log.d(
              'No cache and online - showing shimmers and loading fresh data');
          await initialize();
        }
      }
    }
  }

  void _setupConnectivityListener() {
    _connectivitySubscription =
        _connectivity.connectionStream.listen((isConnected) {
      bool wasOffline = isOffline;
      isOffline = !isConnected;

      if (!isConnected) {
        showOffline();
      } else {
        if (wasOffline) {
          onBackOnline();
        } else {
          hideTopStatus();
        }
      }
    });

    // Handle initial state
    if (isOffline) {
      showOffline();
    }
  }

  /// Load cached data first for immediate display
  Future<void> _loadCachedDataFirst() async {
    log.d('Loading cached data...');

    final cachedResult = await _feedRepository.getCachedFeed();
    isOffline = !cachedResult.isConnected;

    if (isOffline) {
      showOffline();
    }

    // Check if data is not null before accessing posts
    if (cachedResult.data != null && cachedResult.data!.posts.isNotEmpty) {
      feedList = cachedResult.data!.posts;
      postTypeOptions = cachedResult.data!.postTypes;
      hasDataFromCache = true;
      isPostDataLoaded = true;
      hasNoDataToShow = false;

      log.d('Loaded ${feedList.length} posts from cache');

      if (isOffline) {
        Future.delayed(const Duration(milliseconds: 500), () {
          ConnectivitySnackbar.showCachedData(context);
        });
      }
    } else {
      hasDataFromCache = false;

      if (isOffline) {
        hasNoDataToShow = true;
        isPostDataLoaded = true;
        log.d('No cache and offline - showing no data UI');
      } else {
        hasNoDataToShow = false;
        isPostDataLoaded = false;
        log.d('No cache but online - will fetch from API');
      }
    }

    notifyListeners();
  }

  toggleInterested(int index) async {
    if (index < 0 || index >= feedList.length) {
      return;
    }
    // Check connectivity before making API call
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      if (context.mounted) {
        ConnectivitySnackbar.showOffline(context);
      }
      return;
    }

    feedList[index].isInterested = !(feedList[index].isInterested ?? false);
    notifyListeners();
    final response = await _dbService.toggleEvent(feedList[index].id ?? 0);
    if (response.success) {
      if (userProfile == null) return;
      final interestedUsers = feedList[index].interestedUsers;
      if (feedList[index].isInterested == true) {
        interestedUsers.add(TargetUser(
          id: userProfile!.id,
          firstName: userProfile!.firstName,
          lastName: userProfile!.lastName,
          imageUrl: userProfile!.imageUrl,
        ));
      } else {
        interestedUsers.removeWhere((item) => item.id == userProfile!.id);
      }

      notifyListeners();
    }
  }

  void toggleShowMore(int index) {
    if (index < 0 || index >= feedList.length) {
      return;
    }
    feedList[index].isShowMore = !feedList[index].isShowMore;
    notifyListeners();
  }

  // event reach
  void eventReach(int eventId) {
    log.w("@eventReach");
    //through socket
    final data = {
      "eventId": eventId,
      "userId": locator<AuthService>().userProfile!.id
    };
    chatService.socket.emit("event_reach", data);
    notifyListeners();
  }

  /// Save posts to cache via repository
  Future<void> _updateCachedPosts() async {
    await _feedRepository.updateCachedPosts(feedList);
  }

  ///init
  Future<bool> initialize() async {
    radiusController.text = "";
    selectedRadius = "";
    postLoadingIndex = 0;
    postResponse = PostResponse(false, "");

    // Show all posts on app start instead of filtering by current location
    searchLocationText = null;
    selectedLocationLatitude = null;
    selectedLocationLongitude = null;

    // Clear all filters to ensure no filters are applied on app start
    clearFilters();

    // Clear the feed list for refresh
    feedList.clear();
    isPostDataLoaded = false;
    hasDataFromCache = false;
    hasNoDataToShow = false;

    setState(ViewState.idle);
    showLoading();
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 200));

    await getPosts();

    isPostDataLoaded = true;
    hideTopStatus();
    notifyListeners();

    getPostType();
    _addScrollListener();
    return true;
  }

  /// Refreshes the feed by clearing current data and fetching new posts
  Future<void> refreshFeed({bool showStatus = true}) async {
    log.d("refreshFeed() started...");

    if (showStatus) {
      if (topStatus != TopStatus.loading && topStatus != TopStatus.backOnline) {
        showLoading();
      }
    }

    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      showOffline();
      return;
    }

    postLoadingIndex = 0;
    hasNoDataToShow = false;
    isOffline = false;

    selectedRadius = "";
    radiusController.text = "";

    if (feedList.isEmpty) {
      isPostDataLoaded = false;
      notifyListeners();
      // Small delay to let UI render shimmers
      await Future.delayed(const Duration(milliseconds: 50));
    }

    // Fetch fresh posts
    await _refreshFromRepository();

    isPostDataLoaded = true;
    hideTopStatus();
    log.d("refreshFeed() completed");
  }

  /// Refresh feed from repository
  Future<void> _refreshFromRepository() async {
    try {
      final result = await _feedRepository.getFeed(
        page: 0,
        filter: getFilterParams(),
        postType: getPostTypeString(),
        sort: updateSortOption(selectedSortOption),
        radius: selectedRadius.trim().isNotEmpty ? selectedRadius : null,
        location: getLocationSearch(),
      );

      if (result.success && result.data != null) {
        feedList = result.data!.posts;
        log.d('Refreshed ${feedList.length} posts from ${result.source}');
        postLoadingIndex = 1;
        notifyListeners();
      } else {
        log.w('Refresh failed: ${result.errorMessage}');
      }
    } catch (e) {
      log.e('Error refreshing feed: $e');
    } finally {
      isPostDataLoaded = true;
      notifyListeners();
    }
  }

  navigateToPostDetails(int id) {
    log.w("navigateToPostDetails==>$id");
    GoRouter.of(context)
        .push('${AppRoutes.feedPath}/${AppRoutes.postPreviewName}', extra: {
      "id": id,
      "onRefreshFeed": () => refreshFeed(),
    });
  }

  void _initializeUser() async {
    // First try to get cached profile synchronously
    user = authService.userProfile;

    // If no cached profile, load it from repository
    if (user == null) {
      final result = await _profileRepository.getProfile();
      if (result.success && result.data != null) {
        user = result.data;
        log.d('User profile loaded from repository');
      }
    }

    notifyListeners();
  }

  ///Get all post types - now uses repository
  void getPostType() async {
    try {
      final result = await _feedRepository.getPostTypes();

      if (result.success && result.data != null) {
        postTypeOptions = result.data!.postTypes;
        log.d(
            'Loaded ${postTypeOptions.length} post types from ${result.source}');
      }
    } catch (e, s) {
      log.e('@FeedViewModel getPostType exception $e');
      log.e(s);
    }

    notifyListeners();
  }

  _addScrollListener() {
    scrollController.addListener(() {
      bool isEnd = isEndOfPage();
      if (isEnd) {
        getMorePosts();
      }
    });
  }

  ///is end of page
  isEndOfPage({bool isFirstTime = false}) {
    return scrollController.position.pixels ==
            scrollController.position.maxScrollExtent &&
        isLoadingMorePosts == false;
  }

  ///
  bool isCurrentUserPost(int index) {
    if (index < 0 || index >= feedList.length) {
      return false;
    }
    return feedList[index].fkUserId == user?.id;
  }

  /// Updates the friend filters based on the selected relation.
  void updateFriendsFilters(String relation, bool isSelected) {
    if (isSelected) {
      selectedFriendtype.add(relation);
    } else {
      selectedFriendtype.remove(relation);
    }
    notifyListeners();
  }

  /// Marks a post as not interested and removes it from the feed
  void markPostAsNotInterested(int postId) {
    // Remove the post from the feed list
    feedList.removeWhere((post) => post.id == postId);
    // Add a small delay to ensure any open popup menus are closed
    Future.delayed(const Duration(milliseconds: 100), () {
      notifyListeners();
    });
  }

  /// Marks an event as not interested and removes it from the feed
  Future<void> markEventAsNotInterested(int eventId,
      {String reason = "Not my type of event"}) async {
    try {
      final isConnected = await _connectivity.checkConnection();
      if (!isConnected) {
        if (context.mounted) {
          ConnectivitySnackbar.showOffline(context);
        }
        return;
      }

      setState(ViewState.busy);

      // Call the API to mark event as not interested
      final response = await _dbService.markEventNotInterested(eventId, reason);

      if (response.success) {
        // Remove the event from the feed list
        feedList.removeWhere((post) => post.id == eventId);

        // Save updated feed list to cache
        _updateCachedPosts();

        // Add a small delay to ensure any open popup menus are closed
        await Future.delayed(const Duration(milliseconds: 100));

        notifyListeners();

        // Show success message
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

  /// Updates the post type filters based on the selected post type.
  void updatePostTypeFilters(int id, bool isSelected) {
    if (isSelected) {
      selectedOptions.add(id);
      log.w("SelectedFilters: $selectedFriendtype");
    } else {
      selectedOptions.remove(id);
    }
  }

  /// Clears all selected friend types, post type options, and resets the sorting option.
  void clearFilters() {
    selectedFriendtype.clear();
    selectedOptions.clear();

    selectedSortOption = SortingOption.nearestFirst;
    postLoadingIndex = 0;

    selectedLocationLatitude = null;
    selectedLocationLongitude = null;
    searchLocationText = null;
    selectedRadius = "";

    notifyListeners();
  }

  void filterReset() {
    clearFilters();
    selectedFilterIndex = 0;
    radiusController.clear();
    selectedRadius = '';
    notifyListeners();
    getPosts(isLoad: true);
  }

  /// Returns true if any filter has been applied, false otherwise.

  bool isFilterApplied() {
    // Check if any filters are actually applied (not empty or null)
    if (selectedFriendtype.isNotEmpty ||
        selectedOptions.isNotEmpty ||
        (selectedRadius.isNotEmpty && selectedRadius.trim().isNotEmpty) ||
        searchLocationText != null) {
      return true;
    }
    return false;
  }

  getFilterParams() {
    String filters = selectedFriendtype.join(',');
    return filters;
  }

  getPostTypeString() {
    String postTypes = selectedOptions.join(',');
    return postTypes;
  }

  updateSortOption(SortingOption? option) {
    if (option == SortingOption.recentFirst) {
      sort = "createdAt"; // If byRecent is selected
    } else if (option == SortingOption.nearestFirst) {
      sort = "nearest"; // If byNearest is selected
    } else {
      sort = '';
    }
    return sort;
    // Notify listeners to rebuild UI
  }

  getLocationSearch() {
    if (searchLocationText == null) return null;
    return {
      'search': searchLocationText,
      'latitude': selectedLocationLatitude.toString(),
      'longitude': selectedLocationLongitude.toString(),
    };
  }

  /// Fetches posts using the repository
  Future<void> getPosts({bool isLoad = false}) async {
    log.d("getPosts() started...");

    // Check if offline and show snackbar
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      log.d("getPosts() - No internet connection, showing snackbar");
      isOffline = true;
      if (context.mounted) {
        ConnectivitySnackbar.showOffline(context);
      }
      isPostDataLoaded = true;
      if (isLoad) setState(ViewState.idle);
      notifyListeners();
      return;
    }

    if (isLoad) {
      setState(ViewState.busy);
      if (feedList.isEmpty) {
        showLoading();
        isPostDataLoaded = false;
        notifyListeners();
      }
    }
    notifyListeners();

    try {
      final result = await _feedRepository.getFeed(
        page: postLoadingIndex,
        filter: getFilterParams(),
        postType: getPostTypeString(),
        sort: updateSortOption(selectedSortOption),
        radius: selectedRadius.trim().isNotEmpty ? selectedRadius : null,
        location: getLocationSearch(),
      );

      if (result.success && result.data != null) {
        feedList = result.data!.posts;
        log.d("Posts fetched from ${result.source}: ${feedList.length}");
        notifyListeners();
        incrementLoadingIndex();
      } else {
        log.w('Failed to fetch posts: ${result.errorMessage}');
      }

      // If no posts show error when apply filter
      if (feedList.isEmpty && isFilterApplied()) {
        showNoPostDialog();
      }
    } catch (e) {
      log.e("Error in getPosts(): $e");

      final stillConnected = await _connectivity.checkConnection();
      if (!stillConnected && context.mounted) {
        isOffline = true;
        ConnectivitySnackbar.showOffline(context);
      }
    }

    isPostDataLoaded = true;
    if (isLoad) {
      setState(ViewState.idle);
      hideTopStatus();
    }
    notifyListeners();
    log.d("getPosts() completed and listeners notified.");
  }

  showNoPostDialog() {
    GoRouter.of(context).push("/error_dialog", extra: {
      "title": "No posts found for the selected criteria",
      "subTitle": kNoPostFoundText,
      "icon": "$kFeedUrl/warning.png",
      "okButtonText": "Reset",
      "cancelButtonText": "No",
      "isIncludeCancelButton": false,
      "onPressed": () {
        filterReset();
      }
    });
  }

  /// Archives a post with the given [id].
  Future<void> archivePost(int id) async {
    // Check connectivity before archiving
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      if (context.mounted) {
        ConnectivitySnackbar.showOffline(context);
      }
      return;
    }

    setState(ViewState.busy);
    try {
      final RequestResponse response = await _dbService.archivePost(id);
      if (response.success) {
        feedList.removeWhere((element) => element.id == id);
        _updateCachedPosts();

        await Future.delayed(const Duration(milliseconds: 100));

        notifyListeners();
        Fluttertoast.showToast(
          msg: response.data['body'] ?? '',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: kPrimaryColor,
          textColor: Colors.white,
          fontSize: 14.0,
        );
      }
    } catch (e) {
      log.e(e);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  /// Fetches more posts using repository
  Future<void> getMorePosts() async {
    // Check connectivity before getting more posts.
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      if (context.mounted) {
        ConnectivitySnackbar.showOffline(context);
      }
      return;
    }

    try {
      log.d("postLoadingIndex $postLoadingIndex");
      toggleMorePostLoader(true);
      log.w("filters:${getFilterParams()}");
      log.w("PostType:${getPostTypeString()}");

      await Future.delayed(const Duration(seconds: 1), () async {
        final result = await _feedRepository.getMorePosts(
          page: postLoadingIndex,
          filter: getFilterParams(),
          postType: getPostTypeString(),
          sort: updateSortOption(selectedSortOption),
          radius: selectedRadius.trim().isNotEmpty ? selectedRadius : null,
          location: getLocationSearch(),
        );

        toggleMorePostLoader(false);

        if (result.success &&
            result.data != null &&
            result.data!.posts.isNotEmpty) {
          feedList.addAll(result.data!.posts);
          feedList.removeWhere((element) => element.isArchived == true);
          incrementLoadingIndex();
        }
      });
    } catch (e) {
      log.e("FeedViewModel load more exception");
      log.e(e);
    }
    notifyListeners();
  }

  /// Shows a snackbar with a message after 300 milliseconds.
  void snackBarMessage() {
    Future.delayed(const Duration(milliseconds: 300), () {});
  }

  void incrementLoadingIndex() {
    //post pagination index
    postLoadingIndex += 1;
    notifyListeners();
  }

  /// Toggles the more post loader indicator.
  void toggleMorePostLoader(bool status) {
    isLoadingMorePosts = status;
    notifyListeners();
  }

  /// Updates the selected filter index and notifies listeners.
  void toggleFilterItems(int index) {
    selectedFilterIndex = index;
    notifyListeners();
  }

  /// Navigate to the chat screen if the user is available.
  Future<void> navigateToChatScreenIfPossible(int index) async {
    if (isUserAvailable(index)) {
      ///
      await GoRouter.of(context).push(
          "${AppRoutes.conversationPath}${AppRoutes.chatPath}",
          extra: {"user": ChatUser.fromPostObj(feedList[index], true)});
      postLoadingIndex = postLoadingIndex - 1;
      getPosts();
    } else {
      buildUserNotAvailableDialog();
    }
    notifyListeners();
  }

  isUserAvailable(index) {
    return feedList[index].user.id != null;
  }

  navigateToGroupChatScreen(int? groupId) async {
    ///group chat screen
    await GoRouter.of(context).push(
        "${AppRoutes.conversationPath}${AppRoutes.groupChatPath}",
        extra: {"groupId": groupId, 'group': null});
  }

  /// Fetches group information based on the given [groupId].
  Future<void> joinGroup(int groupId) async {
    setState(ViewState.busy);
    try {
      RequestResponse res = await _dbService.addMembersToGroup(
          groupId, [authService.userProfile!.id],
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

  selectReportItem(int index, String title) {
    reportItemId = index;
    postReportText = title;
    notifyListeners();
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

  ///report post
  Future<void> reportPost(int id) async {
    // Check connectivity before reporting
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      if (context.mounted) {
        ConnectivitySnackbar.showOffline(context);
      }
      return;
    }

    setState(ViewState.busy);
    final res = await _dbService.reportPost(id, postReportText);
    if (res['success']) {
      feedList.removeWhere((element) => element.id == id);
      _updateCachedPosts();

      // Add a small delay to ensure any open popup menus are closed
      await Future.delayed(const Duration(milliseconds: 100));

      notifyListeners();
      getRequestSuccessDialogue(res['body'], "Report");
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  getRequestSuccessDialogue(String desc, String title) {
    GoRouter.of(context).push("/responseDialog", extra: {
      'title': title,
      'subTitle': desc,
      'imageUrl': kLottieSuccess,
      'buttonText': 'Ok',
      'onPressed': () {
        GoRouter.of(context).pop();
      },
      'isLottie': true
    });
  }

  ///block post
  Future<void> blockPost(int id) async {
    // Check connectivity before blocking
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      if (context.mounted) {
        ConnectivitySnackbar.showOffline(context);
      }
      return;
    }

    setState(ViewState.busy);
    final res = await _dbService.blockPost(id);
    if (res.success) {
      feedList.removeWhere((element) => element.id == id);
      _updateCachedPosts();

      // Add a small delay to ensure any open popup menus are closed
      await Future.delayed(const Duration(milliseconds: 100));

      notifyListeners();
      getRequestSuccessDialogue(res.data["body"].toString(), "Block");
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  ///delete own post
  Future<void> deletePost(int id) async {
    // Check connectivity before deleting
    final isConnected = await _connectivity.checkConnection();
    if (!isConnected) {
      if (context.mounted) {
        ConnectivitySnackbar.showOffline(context);
      }
      return;
    }

    setState(ViewState.busy);
    try {
      final res = await _dbService.deletePost(id);
      if (res.success) {
        feedList.removeWhere((element) => element.id == id);
        _updateCachedPosts();

        // Add a small delay to ensure any open popup menus are closed
        await Future.delayed(const Duration(milliseconds: 100));

        notifyListeners();
        showDeletePostSuccessDialoge();
      }
    } catch (error, stackTrace) {
      log.e("Exception caught in deletePost $error");
      log.e(stackTrace);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  void showDeletePostSuccessDialoge() {
    GoRouter.of(context).push("/error_dialog", extra: {
      "title": "Post delete successfully!",
      "subTitle":
          "You have successfully deleted your post. It will no longer appear in your feed or be visible to others.",
      "icon": "$kFeedUrl/post_deleted.png",
      "okButtonText": "Ok",
      "cancelButtonText": "No",
      "isIncludeCancelButton": false,
      "onPressed": () {}
    });
  }

  Future<void> setSelectedAddress(Predictions? prediction) async {
    setState(ViewState.busy);
    searchLocationText = prediction?.structuredFormatting?.mainText ?? '';
    searchController.text = '';
    placeApiResponse = null;
    LocationSearch? location =
        await getPlaceAddressDetails(prediction?.placeId ?? "");
    if (location == null) return;
    selectedLocationLatitude = location.lat;
    selectedLocationLongitude = location.lng;
    notifyListeners();
    setState(ViewState.idle);
  }

  Future<void> findPlace(String placeName) async {
    try {
      placeApiResponse = await _locationService.placeAutoComplete(placeName);
      if (placeApiResponse == null) return;
      if (placeApiResponse!.status == "OK") {
        isLocationSearched = true;
      }
    } catch (e) {
      log.e("exception findPlace $e");
    }
    notifyListeners();
  }

  Future<LocationSearch?> getPlaceAddressDetails(String address) async {
    PlaceAddressResponse response =
        await _locationService.getPlaceAddressDetails(address);
    if (response.status == "OK") {
      return response.result?.geometry?.location;
    }
    return null;
  }

  StreamSubscription<Position>? locationStream;

  Future<void> setCurrentLocationSearch() async {
    // Check if user profile is available before proceeding with location services
    final authService = locator<AuthService>();
    if (authService.userProfile == null ||
        authService.userProfile?.id == null ||
        authService.userProfile?.id == 0) {
      log.w("Cannot get current location: User profile not available");
      setState(ViewState.idle);
      notifyListeners();
      return;
    }

    setState(ViewState.busy);
    try {
      Position? position = await _locationService.getCurrentLocation(context);
      _locationService.currentLocation = position;

      selectedLocationLatitude = position?.latitude;
      selectedLocationLongitude = position?.longitude;

      searchLocationText = await _locationService.getAddressFromLatLng(
          LatLng(position?.latitude ?? 0, position?.longitude ?? 0));
      setState(ViewState.idle);
    } catch (e) {
      log.e(e);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  /// Get user's event preferences
  Future<void> getEventPreferences() async {
    try {
      setState(ViewState.busy);

      final response = await _dbService.getEventPreferences();

      if (response.success) {
        log.w(
            "Event preferences loaded: ${response.body?.totalCount ?? 0} preferences");
      } else {
        log.w(
            "Failed to load event preferences: ${response.body?.message ?? 'Unknown error'}");
      }
    } catch (e) {
      log.e("Exception in getEventPreferences: $e");
    } finally {
      setState(ViewState.idle);
      notifyListeners();
    }
  }

  void showLoading() {
    topStatus = TopStatus.loading;
    notifyListeners();
  }

  void showOffline() {
    topStatus = TopStatus.offline;
    notifyListeners();
    // Keep it visible for 2 seconds before hiding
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
    await refreshFeed();
  }

  @override
  dispose() {
    // Cancel connectivity subscription
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
