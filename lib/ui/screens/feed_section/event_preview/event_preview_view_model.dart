import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/single_post_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/router.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/dialogs/auth_dialog.dart';
import 'package:noca/core/models/body/friend_body.dart';
import 'package:noca/core/models/responses/friend_request_body.dart';
import 'package:noca/core/constants/colors.dart';

class EventPreviewViewModel extends BaseViewModel {
  final log = CustomLogger(className: "PostPreviewViewModel");
  final AuthService authService = locator<AuthService>();
  final DatabaseService _databaseService = locator<DatabaseService>();

  PostModel post = PostModel(
      user: TargetUser.dummyUser()); // Provide a valid UserModel instance
  // bool isPostLoaded = false;
  int id;
  List<TargetUser> interestedUsers = [];
  VoidCallback? onRefreshFeed;
  EventPreviewViewModel(this.id) {
    fetchPostDetails();
  }

  @override
  void setState(ViewState state) {
    super.setState(state);
    _safeNotifyListeners();
  }

  Future<void> fetchPostDetails() async {
    setState(ViewState.busy);
    final SinglePostResponse response =
        await _databaseService.getSinglePost(id);
    post = response.post;
    getInterestedFriends(post);
    // for (var element in post.eventInterestList) {
    // log.w("element: ${element.user?.toJson()}");
    // }
    // log.w();
    // isPostLoaded = true;
    setState(ViewState.idle);
  }

  getInterestedFriends(PostModel post) {
    for (var response in post.eventInterestList.validateNull) {
      if (response.user != null) {
        // log.w("response.user: ${response.user?.toJson()}");
        interestedUsers.add(response.user!);
      }
    }
    notifyListeners();
  }

  toggleInterested() async {
    post.isInterested = !post.isInterested!;

    notifyListeners();
    final response = await _databaseService.toggleEvent(post.id ?? 0);
    if (response.success) {
      Fluttertoast.showToast(
        msg: response.data['body'],
        toastLength: Toast.LENGTH_SHORT,
      );
      if (post.isInterested == true) {
        interestedUsers.add(TargetUser(
          id: locator<AuthService>().userProfile?.id,
          firstName: locator<AuthService>().userProfile?.firstName,
          lastName: locator<AuthService>().userProfile?.lastName,
          imageUrl: locator<AuthService>().userProfile?.imageUrl,
        ));
      } else {
        interestedUsers.removeWhere((item) {
          return item.id == locator<AuthService>().userProfile?.id;
        });
      }
      notifyListeners();
    }
  }

  toggleShowMore() {
    post.isShowMore = !post.isShowMore;
    notifyListeners();
  }

  void navigateToChatScreenIfPossible() {
    if (isUserAvailable()) {
      ChatUser user = ChatUser.fromPostObj(post, true);

      ///
      // Get.to(ChatView(user: user));
      GoRouter.of(getContext!).go(
          "${AppRoutes.conversationPath}${AppRoutes.chatPath}",
          extra: {"user": user});
    } else {
      buildUserNotAvailableDialog();
    }
    notifyListeners();
  }

  isUserAvailable() {
    return post.user.id != null;
  }

  buildUserNotAvailableDialog() {
    return showDialog(
        context: getContext!,
        builder: (context) => AuthDialog(
              title: "User",
              message: "This user can't be reached at the moment.",
              onTap: () {},
            ));
  }

  /// Get user's event preferences
  Future<void> getEventPreferences() async {
    try {
      setState(ViewState.busy);

      final response = await _databaseService.getEventPreferences();

      if (response.success) {
        log.w(
            "Event preferences loaded: ${response.body?.totalCount ?? 0} preferences");
        // You can store the preferences here if needed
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

  /// Mark event as not interested
  Future<void> markEventAsNotInterested(
      [String reason = "Not my type of event"]) async {
    try {
      setState(ViewState.busy);

      final response =
          await _databaseService.markEventNotInterested(post.id ?? 0, reason);

      if (response.success) {
        Fluttertoast.showToast(
          msg: response.body?.message ?? "Event marked as not interested",
          toastLength: Toast.LENGTH_SHORT,
        );

        // Navigate back since the event is no longer relevant
        if (getContext!.mounted) {
          Navigator.of(getContext!).pop();
        }

        // Refresh the feed list
        onRefreshFeed?.call();
      } else {
        Fluttertoast.showToast(
          msg: response.body?.message ??
              "Failed to mark event as not interested",
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    } catch (e) {
      log.e("Exception in markEventAsNotInterested: $e");
      Fluttertoast.showToast(
        msg: "An error occurred",
        toastLength: Toast.LENGTH_SHORT,
      );
    } finally {
      setState(ViewState.idle);
      notifyListeners();
    }
  }

  /// Report event
  Future<void> reportEvent(int postId, String reason) async {
    try {
      setState(ViewState.busy);

      final response = await _databaseService.reportPost(
        postId,
        reason,
      );

      if (response['success'] == true) {
        Fluttertoast.showToast(
          msg: response['body'] ?? "Event reported successfully",
          toastLength: Toast.LENGTH_SHORT,
        );
        if (GoRouter.of(getContext!).canPop()) {
          GoRouter.of(getContext!).pop();
        }

        // Refresh the feed list
        onRefreshFeed?.call();
      } else {
        Fluttertoast.showToast(
          msg: "Failed to report event",
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    } catch (e) {
      log.e("Exception in reportEvent: $e");
      Fluttertoast.showToast(
        msg: "An error occurred while reporting",
        toastLength: Toast.LENGTH_SHORT,
      );
    } finally {
      setState(ViewState.idle);
      notifyListeners();
    }
  }

  /// Select report item
  void selectReportItem(int index, String title) {
    // This method can be implemented if needed for report item selection
    log.w("Report item selected: $index - $title");
  }

  /// Get report item ID
  int get reportItemId => 0; // Default value, can be updated if needed

  // Friend request related properties
  AddFriendBody addFriendBody = AddFriendBody();
  AddFriendResponse? addFriendResponse;
  TextEditingController phoneCtrl = TextEditingController();

  // Getters for dialog compatibility
  set numberDoesntMatch(bool value) {
    _numberDoesntMatch = value;
    _safeNotifyListeners();
  }

  bool get numberDoesntMatch => _numberDoesntMatch;

  bool _numberDoesntMatch = false;
  bool _isDialogActive = true;

  /// Send friend request
  Future<void> addFriend(String? id) async {
    // Check if context is still valid before starting
    if (!getContext!.mounted) return;

    setState(ViewState.busy);
    numberDoesntMatch = false;
    _safeNotifyListeners();

    try {
      ///assign id
      addFriendBody.fkTargetId = id;
      addFriendResponse = await _databaseService.addFriend(addFriendBody);

      // Check if context is still valid after async operation
      if (!getContext!.mounted) return;

      if (addFriendResponse == null) return;
      if (addFriendResponse?.success ?? false) {
        Fluttertoast.showToast(
          msg: "Request sent successfully!",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: kPrimaryColor,
          textColor: Colors.white,
          fontSize: 14.0,
        );

        // Reset the form
        addFriendBody = AddFriendBody();

        // Check if context is still valid before popping
        if (getContext!.mounted) {
          GoRouter.of(getContext!).pop();
        }
      } else {
        numberDoesntMatch = true;
        _safeNotifyListeners();
      }
    } catch (error, stacktrace) {
      log.e("@addFriend Exception caught $error");
      log.e(stacktrace);
    }

    // Only update state if context is still valid
    if (getContext!.mounted) {
      setState(ViewState.idle);
      _safeNotifyListeners();
    }
  }

  /// Safely notify listeners with context validation
  void _safeNotifyListeners() {
    try {
      if (getContext!.mounted && _isDialogActive) {
        notifyListeners();
      }
    } catch (e) {
      log.e("Error notifying listeners: $e");
    }
  }

  /// Mark dialog as inactive (called when dialog is closing)
  void markDialogInactive() {
    _isDialogActive = false;
  }

  /// Mark dialog as active (called when dialog is opening)
  void markDialogActive() {
    _isDialogActive = true;
  }
}
