// import 'package:noca/core/models/other_models/feed_filter.dart';
// import 'package:noca/core/models/responses/feed-filter_response.dart';
import 'package:noca/core/enums/filter_type.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';

// import 'package:noca/core/services/database_service.dart';
// import 'package:noca/locator.dart';
class FeedFilterViewModel extends BaseViewModel {
  List<String> selectedOptions = [];
  // final DatabaseService _dbService = locator<DatabaseService>();
  // late FeedFilterResponse feedFilterResponse;
  bool? isFeedFilterLoaded = false;
  final log = CustomLogger(className: "FeedFilterViewModel");

  ///
  // FeedFilterModel? feedFilterModel;
  int postLoadingIndex = 0;
  bool isPostDataLoaded = false;
  String visibleTo = 'Friends Only';
  bool isLoadingMorePosts = false;

  ///
  bool showFriends = false;
  bool showFriendsOfFriends = false;
  bool showBestFriends = false;
  bool showAllFriends = false;

  ///
  FilterType type = FilterType.friend;

  List<String> locationOptions = [
    "5 km",
    "10 km",
    "15 km",
    "20 km",
    "25 km",
    "30 km",
    "35 km"
  ];
  List<String> postTypeOptions = ["Invitation", "Travel", "Food", "Event"];
  List<String> selectedPostTypes = [];

  int selectedIndex = 0;

  Future<void> getPostTypes() async {}

  togglePostType(type) {}

  toggleFriends(type, val) {
    type = val;
    notifyListeners();
  }

  getFilters() async {
    try {
      // feedFilterModel = await _dbService.getFeedFilter();
    } catch (e, s) {
      log.e("@getFeedFilter Exception $e");
      log.e(s);
      isFeedFilterLoaded = true;
    }
    notifyListeners();
  }

  // updateFilters()async {
  //   try{
  //     feedFilterResponse=await _dbService.updateFeedFilter(body);
  //   }
  //   catch(e,s){
  //     log.e('@updateFeedFilter Exception $e');
  //     log.e(s);
  //     isFeedFilterLoaded=true;
  //   }
  //   notifyListeners();
  // }

  resetFilters() {
    log.w("@resetFilters");
    selectedIndex = 0;
    selectedPostTypes = [];
    showFriends = false;
    showFriendsOfFriends = false;
    showBestFriends = false;
    showAllFriends = false;
    notifyListeners();
  }

  onSelect(int index) {
    if (selectedIndex == index) {
      selectedIndex = -1;
      return;
    }

    selectedIndex = index;
    notifyListeners();
  }

  void toggleFilterItems(FilterType fType) {
    type = fType;
    notifyListeners();
  }
}
