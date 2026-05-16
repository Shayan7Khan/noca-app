import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/models/responses/create_group_response.dart';
import 'package:noca/core/models/responses/single_post_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/router.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/dialogs/auth_dialog.dart';

class PostPreviewViewModel extends BaseViewModel {
  final log = CustomLogger(className: "PostPreviewViewModel");
  final AuthService authService = locator<AuthService>();
  final DatabaseService _databaseService = locator<DatabaseService>();

  late PostModel post;
  // bool isPostLoaded = false;
  int id;

  int reportItemId = -1;
  String postReportText = "";
  VoidCallback? onRefreshFeed;
  PostPreviewViewModel(this.id) {
    fetchPostDetails();
  }

  Future<void> fetchPostDetails() async {
    setState(ViewState.busy);
    final SinglePostResponse response =
        await _databaseService.getSinglePost(id);
    post = response.post;
    log.w(post.toJson());
    // isPostLoaded = true;
    setState(ViewState.idle);
    notifyListeners();
  }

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
        GoRouter.of(getContext!).go(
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

  void navigateToChatScreenIfPossible() {
    if (isUserAvailable()) {
      ChatUser user = ChatUser.fromPostObj(post, true);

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

  /// Select report item
  void selectReportItem(int index, String title) {
    reportItemId = index;
    postReportText = title;
    notifyListeners();
  }

  /// Report post
  Future<void> reportPost(int id) async {
    setState(ViewState.busy);
    final res = await _databaseService.reportPost(id, postReportText);
    log.w("reportPost response: ${res.toString()}");
    setState(ViewState.idle);
    notifyListeners();
  }

  /// Block post
  Future<void> blockPost(int id) async {
    setState(ViewState.busy);
    try {
      final res = await _databaseService.blockPost(id);
      log.w("blockPost response: ${res.toString()}");

      if (res.success) {
        log.w("User blocked successfully");
        setState(ViewState.idle);

        // Navigate back to previous screen after successful blocking
        GoRouter.of(getContext!).pop();

        // Refresh the feed list
        onRefreshFeed?.call();
        return;
      }
    } catch (error) {
      log.e("Exception caught in blockPost $error");
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  /// Delete post
  Future<void> deletePost(int id) async {
    setState(ViewState.busy);
    try {
      final res = await _databaseService.deletePost(id);
      if (res.success) {
        log.w("Post deleted successfully");
        setState(ViewState.idle);

        // Navigate back to previous screen after successful deletion

        GoRouter.of(getContext!).pop();

        return;
      }
    } catch (error) {
      log.e("Exception caught in deletePost $error");
    }
    setState(ViewState.idle);
  }

  /// Archive post
  Future<void> archivePost(int id) async {
    setState(ViewState.busy);
    try {
      final RequestResponse response = await _databaseService.archivePost(id);
      if (response.success) {
        log.w("Post archived successfully");
        setState(ViewState.idle);

        // Navigate back to previous screen after successful archiving
        GoRouter.of(getContext!).pop();

        return;
      }
    } catch (error) {
      log.e("Exception caught in archivePost $error");
    }
    setState(ViewState.idle);
    notifyListeners();
  }
}
