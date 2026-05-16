import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/responses/archived_posts_response.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';

class ArchivePostScreenViewModel extends BaseViewModel {
  final _dbService = locator<DatabaseService>();
  final authService = locator<AuthService>();
  final log = CustomLogger(className: "ArchivePostScreenViewModel");
  List<PostModel> archivedPosts = [];
  bool isPostDataLoaded = false;
  ArchivePostScreenViewModel(BuildContext context) {
    getArchivedPosts();
  }

  Future<void> getArchivedPosts() async {
    setState(ViewState.busy);
    try {
      final ArchivePostResponse response = await _dbService.getArchivedPosts();
      if (response.success ?? false) {
        archivedPosts = response.posts ?? [];
        descendingOrder();
        isPostDataLoaded = true;
      }
    } catch (e) {
      log.e(e);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  descendingOrder() {
    archivedPosts
        .sort((a, b) => (b.updatedAt ?? 0).compareTo(a.updatedAt ?? 0));
    notifyListeners();
  }

  Future<void> archivePost(int id) async {
    setState(ViewState.busy);
    try {
      final RequestResponse response = await _dbService.archivePost(id);
      if (response.success) {
        archivedPosts.removeWhere((element) => element.id == id);
        Fluttertoast.showToast(
          msg: response.data['body'],
          toastLength: Toast.LENGTH_SHORT, // Duration: short or long
          gravity: ToastGravity.BOTTOM, // Position of the toast
          backgroundColor: kPrimaryColor,
          textColor: Colors.white,
          fontSize: 14.0,
        );
        getArchivedPosts();
      }
    } catch (e) {
      log.e(e);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  ///delete own post
  Future<void> deletePost(int id, context) async {
    setState(ViewState.busy);
    try {
      final res = await _dbService.deletePost(id);
      if (res.success) {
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

        getArchivedPosts();
      }
    } catch (error, stackTrace) {
      log.e("Exception caught in deletePost $error");
      log.e(stackTrace);
    }
    setState(ViewState.idle);
    notifyListeners();
    getArchivedPosts();
  }
}
