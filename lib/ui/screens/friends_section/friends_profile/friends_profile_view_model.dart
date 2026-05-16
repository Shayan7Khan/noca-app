import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/body/accept_friend_request_body.dart';
import 'package:noca/core/models/body/friend_body.dart';
import 'package:noca/core/models/body/reject_body.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/friends_model.dart';
import 'package:noca/core/models/other_models/friends_profile_model.dart';
import 'package:noca/core/models/other_models/mutual_friend_model.dart';
// import 'package:noca/core/models/other_models/chat_user.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/accept_friend_req_res.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/models/responses/best_friend_response.dart';
import 'package:noca/core/models/responses/create_group_response.dart';
import 'package:noca/core/models/responses/friend_request_body.dart';
import 'package:noca/core/models/responses/other_user_profile_res.dart';
import 'package:noca/core/models/responses/unfriend_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/router.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/location_service.dart';
import 'package:noca/core/services/url_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/dialogs/friend_request_validation_dialog.dart';
import 'package:noca/ui/custom_widgets/other/pop_up_menu.dart';
// import 'package:noca/core/extensions/list.extension.core.dart';

class FriendsProfileViewModel extends BaseViewModel {
  ///log
  final log = CustomLogger(className: "UserProfileViewModel");

  ///services
  final AuthService authService = locator<AuthService>();
  final DatabaseService _databaseService = locator<DatabaseService>();

  ///objects
  List<PostModel>? posts;
  FriendsUserDataModel? userData;
  AddFriendBody addFriendBody = AddFriendBody();
  TextEditingController requestValidationTextCntrl = TextEditingController();
  AcceptFriendRequestBody acceptBody = AcceptFriendRequestBody();
  RejectBody rejectBody = RejectBody();

  ///response object
  late AddFriendResponse? addFriendResponse;
  FriendsUserProfileResponse? profileResponse;

  ///bool
  bool isDataLoaded = false;
  bool isSettingEnable = false;
  bool numberDoesntMatch = false;

  ///
  bool isRequested = false;
  bool isRequestReceived = false;

  ///string
  String localCountryCode = "";
  String postReportText = "";

  ///int
  int targetUserId;
  int reportItemId = -1;
  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;
  int get getCurrentUserId => authService.userProfile!.id;

  ///controller
  late TabController tabController;
  late ScrollController? scrollViewController;
  TextEditingController phoneCtrl = TextEditingController();

  ///list
  List<MutualFriendModel>? listOfMutualFriends;

  ///key
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  late BuildContext context;

  ///constructor
  FriendsProfileViewModel(
      TickerProvider tickerProvider, this.targetUserId, this.context) {
    ///initialize tab controller , length 2 , initial index 0
    tabController =
        TabController(length: 2, vsync: tickerProvider, initialIndex: 0);
    initialize();
  }

  ///init
  initialize() async {
    localCountryCode = authService.countryCode;

    ///
    tabController.addListener(_handleTabController);
    scrollViewController = ScrollController();

    ///
    await _getFriendsProfile();
    // Only fetch location name if location data exists and has meaningful coordinates
    if (profileResponse?.userProfile?.location != null &&
        profileResponse?.userProfile?.location?.latitude != null &&
        profileResponse?.userProfile?.location?.longitude != null &&
        profileResponse?.userProfile?.location?.latitude != 0.0 &&
        profileResponse?.userProfile?.location?.longitude != 0.0) {
      await _getFriendsLastLocationName();
    }

    _loadDataCheck();
    notifyListeners();
  }

  bool isCurrentUserPost(int index) {
    return posts?[index].fkUserId == authService.userProfile!.id;
  }

  _getFriendsLastLocationName() async {
    try {
      final location = profileResponse?.userProfile?.location;
      if (location != null &&
          location.latitude != null &&
          location.longitude != null &&
          location.latitude != 0.0 &&
          location.longitude != 0.0) {
        final address = await LocationService().getAddressFromLatLng(
            LatLng(location.latitude!, location.longitude!));

        // Only update if we got a meaningful address
        if (address.isNotEmpty) {
          location.name = address;
        }
      }
    } catch (e) {
      log.w("Could not fetch location name: $e");
    }
    notifyListeners();
  }

  ///handle tab controller
  void _handleTabController() {
    _currentTabIndex = tabController.index;
    notifyListeners();
  }

  ///get user data from api
  Future<void> _getFriendsProfile() async {
    setState(ViewState.busy);
    log.w("_getFriendsProfile");
    try {
      profileResponse =
          await _databaseService.getOtherUserProfile(targetUserId);
      if (profileResponse?.success ?? false) {
        isRequestReceived =
            profileResponse?.userProfile?.userData.requestReceived ?? false;
        isRequested =
            profileResponse?.userProfile?.userData.requestSent ?? false;
        _setUserData();
        _setPosts();
        _setMutualFriendsList();
      }
    } catch (error, stackTrace) {
      log.e("exception in FriendsProfileViewModel/getUSerData $error");
      log.e(stackTrace);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  ///set user data
  void _setUserData() {
    log.w("_setUserData");
    if (profileResponse != null) {
      if (profileResponse!.userProfile != null) {
        userData = profileResponse!.userProfile!.userData;
      }
    }
    notifyListeners();
  }

  ///load data
  void _loadDataCheck() {
    isDataLoaded = true;
    notifyListeners();
  }

  ///set posts
  void _setPosts() {
    log.w("_setPosts");
    if (profileResponse?.userProfile?.userData.posts.isNotEmpty ?? false) {
      posts = profileResponse?.userProfile?.userData.posts;
    }
    notifyListeners();
  }

  ///set mutual friends in list
  void _setMutualFriendsList() {
    log.w("_setMutualFriendsList");
    if (profileResponse?.userProfile?.listOfMutualFriends.isNotEmpty ?? false) {
      listOfMutualFriends = profileResponse?.userProfile?.listOfMutualFriends;
    }
    notifyListeners();
  }

  ///add friend api
  Future<void> addFriend(String? id) async {
    setState(ViewState.busy);
    numberDoesntMatch = false;
    notifyListeners();
    try {
      ///assign id
      addFriendBody.fkTargetId = id;
      addFriendResponse = await _databaseService.addFriend(addFriendBody);

      if (addFriendResponse == null) return;
      if (addFriendResponse?.success ?? false) {
        // _getFriendsProfile();
        isRequested = true;
        notifyListeners();
        GoRouter.of(context).pop();
        Fluttertoast.showToast(
          msg: "Request sent successfully!",
          toastLength: Toast.LENGTH_SHORT, // Duration: short or long
          gravity: ToastGravity.BOTTOM, // Position of the toast
          backgroundColor: kPrimaryColor,
          textColor: Colors.white,
          fontSize: 14.0,
        );

        addFriendBody = AddFriendBody();
      } else {
        numberDoesntMatch = true;
        notifyListeners();
      }
    } catch (error, stacktrace) {
      log.e("@addFriend Exception caught $error");
      log.e(stacktrace);
    }

    setState(ViewState.idle);
    notifyListeners();
  }

  ///unfriend api
  void unFriendUser(int id) async {
    setState(ViewState.busy);
    try {
      final UnfriendResponse response = await _databaseService.unFriendUser(id);
      if (response.success) {
        GoRouter.of(context).push("/error_dialog", extra: {
          "title": "User removed from friends",
          "subTitle":
              "You have successfully unfriend this user. They will no longer appear in your friends list.",
          "icon": "$kFriendsUrl/user_remove.png",
          "okButtonText": "Ok",
          "cancelButtonText": "No",
          "isIncludeCancelButton": false,
          "onPressed": () {
            GoRouter.of(context).pop();
            GoRouter.of(context).pop();
            GoRouter.of(context)
                .go(AppRoutes.friendsPath, extra: {"tabIndex": 0});
          }
        });
      } else {
        GoRouter.of(context).push("/responseDialog", extra: {
          'title': "Error",
          'subTitle': response.error,
          'imageUrl': kLottieFailure,
          'buttonText': 'Ok',
          'onPressed': () {
            GoRouter.of(context).pop();
          },
          'isLottie': true
        });
      }
    } catch (e) {
      log.d("Exception in FriendsViewModel unFriend");
      log.d(e);
    }
    setState(ViewState.idle);
  }

  ///toggle best friend api
  void toggleBestFriend() async {
    log.w("@toggleBestFriend");

    setState(ViewState.busy);
    try {
      BestFriendResponse response = await _databaseService
          .bestFriend(profileResponse?.userProfile?.friend?.id ?? -1);

      ///
      if (response.success) {
        bool isBest = isMyBestFriend(profileResponse?.userProfile?.friend ??
            FriendsModel(friend: FriendsModelUser.dummyUser()));
        if (isBest) {
          GoRouter.of(context).push("/error_dialog", extra: {
            "title": "Status changed to friend",
            "subTitle":
                "This user's status has been downgraded from best friend to friend. they now be highlighted as friend.",
            "icon": "$kFriendsUrl/friend_status.png",
            "okButtonText": "Ok",
            "cancelButtonText": "No",
            "isIncludeCancelButton": false,
            "onPressed": () {
              // GoRouter.of(context).pop();
            }
          });
          removeFromBestFriend(profileResponse?.userProfile?.friend ??
              FriendsModel(friend: FriendsModelUser.dummyUser()));
        } else {
          GoRouter.of(context).push("/error_dialog", extra: {
            "title": "Best friend status granted",
            "subTitle":
                "The status for friend has been changed to best friend. They will now be highlighted as best friend.",
            "icon": "$kFriendsUrl/best_friend_status.png",
            "okButtonText": "Ok",
            "cancelButtonText": "No",
            "isIncludeCancelButton": false,
            "onPressed": () {
              // GoRouter.of(context).pop();
            }
          });
          makeBestFriend(profileResponse?.userProfile?.friend ??
              FriendsModel(friend: FriendsModelUser.dummyUser()));
        }

        // dialog(response);
      }
    } catch (e) {
      log.e("Exception FriendsViewModel/addAsBestFriend");
      log.e(e);
    }

    setState(ViewState.idle);
    notifyListeners();
  }

  ///make this user as a best friend
  makeBestFriend(FriendsModel friend) {
    if (getCurrentUserId == friend.fkSourceId) {
      friend.bestFriendInitiatedBySource = true;
    } else {
      friend.bestFriendInitiatedByTarget = true;
    }
    notifyListeners();
  }

  ///remove this user from best friend
  removeFromBestFriend(FriendsModel friend) {
    if (getCurrentUserId == friend.fkSourceId) {
      friend.bestFriendInitiatedBySource = false;
    } else {
      friend.bestFriendInitiatedByTarget = false;
    }
    notifyListeners();
  }

  ///check if this user is best friend
  isMyBestFriend(FriendsModel friend) {
    return (getCurrentUserId == friend.fkSourceId &&
            (friend.bestFriendInitiatedBySource ?? false) == true) ||
        (getCurrentUserId == friend.fkTargetId &&
            (friend.bestFriendInitiatedByTarget ?? false) == true);
  }

  dialog(response) {
    GoRouter.of(context).push("/responseDialog", extra: {
      "title": profileResponse?.userProfile?.isBestFriend ?? false
          ? "Best Friend"
          : "Friend",
      'subTitle': response.body?.message ?? "",
      'imageUrl': kLottieSuccess,
      'buttonText': "Ok",
      'onPressed': () => GoRouter.of(context).pop(),
      'isLottie': true
    });
  }

  ///report user api
  void reportUser(int id) async {
    setState(ViewState.busy);
    try {
      final response =
          await _databaseService.reportUser(id, reason: postReportText);
      if (response.success) {
        GoRouter.of(context).push("/error_dialog", extra: {
          "title": "Report Submitted",
          "subTitle":
              "The user has been reported. We will investigate the issue and take necessary measures if required. Thank you for helping us maintain a safe community.",
          "icon": "$kFriendsUrl/warning1.png",
          "okButtonText": "Ok",
          "cancelButtonText": "No",
          "isIncludeCancelButton": false,
          "onPressed": () {}
        });
      }
    } catch (e) {
      log.e("Exception in report user $e");
    }
    setState(ViewState.idle);
  }

  void navigateToChatScreenIfPossible(int index) {
    GoRouter.of(context).go(
        "${AppRoutes.conversationPath}${AppRoutes.chatPath}",
        extra: {"user": ChatUser.fromPostObj(posts![index], true)});
    notifyListeners();
  }

  ///dial phone
  dialPhone(phone) {
    UrlService().launchPhoneDialer(phone);
  }

  buildCustomMenu(PostModel post) {
    int userId = post.user.id ?? 0;
    int postId = post.id ?? 0;

    return CustomPopUpMenu(
      title: 'Actions',
      topics: isCurrentUser(userId)
          ? const ["Edit", "Delete"]
          : const ["Report", "Block"],
      icons: isCurrentUser(userId)
          ? const [kEditImage, kCloseImage]
          : const [kInfoCircleImage, kCloseImage],
      action: (val) {
        // } else {
        otherUserPopUpActions(val, postId,
            "${post.user.firstName ?? ""} ${post.user.lastName ?? ""}");
        // }
      },
      menuIcon: Image.asset(
        kDotVertImage,
        height: 20.h,
        width: 20.w,
        color: kBlackColor,
      ),
    );
  }

  bool isCurrentUser(int userId) =>
      userId == locator<AuthService>().userProfile?.id;

  void otherUserPopUpActions(int val, int postId, String userName) {
    {
      if (val == 1) {
        GoRouter.of(context).push("/reportUserPostDialog", extra: {
          "id": postId,
          "onReportPost": (int postId) {
            reportPost(postId);
          },
          "onSelectItem": (int index, String title) {
            selectReportItem(index, title);
          },
          "reportItemId": reportItemId,
          "userName": userName,
          "type": 'User',
        });
      } else if (val == 2) {
        blockPost(postId);
      }
    }
  }

  ///report post
  Future<void> reportPost(int postId) async {
    setState(ViewState.busy);
    final res = await _databaseService.reportPost(postId, postReportText);
    if (res['success']) {
      getRequestSuccessDialogue(res['body'], "Report");
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  ///block post
  Future<void> blockPost(int postId) async {
    setState(ViewState.busy);
    final res = await _databaseService.blockPost(postId);
    if (res.success) {
      getRequestSuccessDialogue(res.data['body'].toString(), "Block");
    }
    setState(ViewState.idle);
    notifyListeners();
    // getPosts();
  }

  getRequestSuccessDialogue(String desc, String title) {
    GoRouter.of(context).push("/responseDialog", extra: {
      "title": title,
      'subTitle': desc,
      'imageUrl': kLottieSuccess,
      'buttonText': "Ok",
      'onPressed': () {
        GoRouter.of(context).pop();
      },
      'isLottie': true,
    });
  }

  selectReportItem(int index, String title) {
    reportItemId = index;
    postReportText = title;
    notifyListeners();
  }

  showAcceptDialog() async {
    await GoRouter.of(context).push("/friendRequestAcceptRejectDialog", extra: {
      'friendImageUrl': userData?.imageUrl ?? '',
      'friendName': '${userData?.firstName} '
          '${userData?.lastName}',
      'note': "No notes attached",
      'onAccept': (String phoneNumber) async {
        if (requestValidationTextCntrl.text.isNotEmpty) {
          await acceptFriendRequest(userData?.id ?? 0);
        }
      },
      'onReject': () {
        GoRouter.of(context).pop();
        showRejectConfirmationDialogue(userData?.id ?? 0);
      },
      'onCodeChange': (code) {
        acceptBody.code = "+${code.dialCode}";
      },
      'onPhoneNumberChanged': (PhoneNumber phone) {
        // /exclude non numeric characters
        String outputString =
            _excludeNonNumericCharacters(phone.number.toString());
        log.d(outputString);

        ///phone number is updated
        phone.number = outputString;

        ///assign to controller
        requestValidationTextCntrl.text = outputString;
        acceptBody.code = phone.countryCode;
        acceptBody.phone = phone.number;

        ///move cursor to the end
        requestValidationTextCntrl.selection = TextSelection.fromPosition(
            TextPosition(offset: requestValidationTextCntrl.text.length));
      },
      'numberDoesntMatch': numberDoesntMatch,
      'phoneController': requestValidationTextCntrl,
    });
    requestValidationTextCntrl.text = '';
    numberDoesntMatch = false;
    isnumberMismatch = false;
    notifyListeners();
  }

  ///
  /// This function sets the state to busy, requests the group info from the
  /// database service, and checks if the response is successful. If the
  /// response is successful and the group object is not null, it assigns the
  /// group object to the [postGroup] variable. Finally, it sets the state to
  /// idle and notifies the listeners about the data update.
  ///
  /// [groupId] is the id of the group.
  Future<void> joinGroup(int groupId) async {
    setState(ViewState.busy);
    try {
      RequestResponse res = await _databaseService.addMembersToGroup(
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

  bool _isNumeric(String? s) {
    if (s == null) {
      return false;
    }
    return double.tryParse(s) != null;
  }

  String _excludeNonNumericCharacters(String inputString) {
    String outputString = "";
    for (int i = 0; i < inputString.length; i++) {
      if (_isNumeric(inputString[i])) {
        outputString += inputString[i];
      }
    }
    return outputString;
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

  showRejectDialog() {
    GoRouter.of(context).push("/error_dialog", extra: {
      "title": "Reject Friend Request",
      "subTitle":
          "Are you sure you want to Reject Friend Request? This action can not be undone.",
      "icon": "$kFriendsUrl/warning1.png",
      "okButtonText": "Yes",
      "cancelButtonText": "No",
      "onPressed": () {
        rejectFriendRequest(userData?.id ?? 0);
      }
    });
  }

  void rejectWithStatus(userId, status) {
    rejectBody.status = status;
    rejectBody.fkTargetId = userId;
    notifyListeners();
  }

  Future<void> rejectFriendRequest(int userId) async {
    rejectWithStatus(userId, kRejectedText);
    setState(ViewState.busy);
    try {
      final approvalResponse =
          await _databaseService.rejectFriendRequest(rejectBody);

      if (approvalResponse.success) {
        ///
        GoRouter.of(context).pop();
        approvalSuccessDialog(
            kRequestRejected, approvalResponse.approval?.message ?? "");
        acceptBody = AcceptFriendRequestBody();
      } else {
        getErrorDialog("Request Reject", approvalResponse.error ?? "");
      }
    } catch (error, stackTrace) {
      log.e('@FriendsViewModel rejectFriendRequest exception $error');
      log.e(stackTrace);
    }
    setState(ViewState.idle);
    notifyListeners();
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

  void acceptWithStatus(userId, status) {
    acceptBody.status = status;
    acceptBody.fkTargetId = userId;
    notifyListeners();
  }

  Future<void> acceptFriendRequest(int userId) async {
    acceptWithStatus(userId, "Approved");
    // GoRouter.of(context).pop();
    // approvalSuccessDialog(kRequestAccepted, "Request accespted ");
    // return;
    numberDoesntMatch = false;
    notifyListeners();

    try {
      ApprovalResponse approvalResponse =
          await _databaseService.acceptFriendRequest(acceptBody);
      if (approvalResponse.success) {
        GoRouter.of(getContext!).pop();
        _getFriendsProfile();
        isRequested = true;
        notifyListeners();
        Future.delayed(const Duration(milliseconds: 100), () {
          approvalSuccessDialog(
              kRequestAccepted, approvalResponse.approval?.message ?? "");
        });
        acceptBody = AcceptFriendRequestBody();
      } else {
        numberDoesntMatch = true;
        isnumberMismatch = true;
        log.w("isnumberMismatch $isnumberMismatch");
        notifyListeners();
      }
    } catch (error, stackTrace) {
      log.e('@FriendsViewModel acceptFriendRequest exception $error');
      log.e(stackTrace);
    }
    notifyListeners();
  }

  void approvalSuccessDialog(String title, String msg) {
    GoRouter.of(getContext!).push("/responseDialog", extra: {
      'title': title,
      'subTitle': msg,
      'imageUrl': kCompleteImage,
      'buttonText': 'Ok',
      'onPressed': () {
        GoRouter.of(getContext!).pop();
        // GoRouter.of(getContext!).pop();
        ///going to friends screen
        // GoRouter.of(getContext!)
        //     .go(AppRoutes.friendsPath, extra: {"tabIndex": 0});
      },
      'isLottie': false
    });
  }
}
