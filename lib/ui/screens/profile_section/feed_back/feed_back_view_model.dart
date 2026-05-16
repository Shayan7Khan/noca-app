import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/responses/feedback_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/locator.dart';

class FeedBackViewModel extends BaseViewModel {
  final log = CustomLogger(className: "FeedBackViewModel");
  final _dbService = locator<DatabaseService>();
  int rating = 5;
  TextEditingController detailsCtrl = TextEditingController();
  FocusNode focusNode = FocusNode();
  int selectedEmojiIndex = 5;
  late BuildContext context;
  FeedBackViewModel(this.context);
  void sendFeedback() async {
    focusNode.canRequestFocus = false;
    focusNode.unfocus();
    if (detailsCtrl.text.isEmpty) return;

    setState(ViewState.busy);
    try {
      final FeedBackResponse response =
          await _dbService.feedback(detailsCtrl.text.trim(), rating);
      if (response.success) {
        GoRouter.of(context).push("/responseDialog", extra: {
          "title": "Feedback",
          "subTitle": "Your Feedback is submitted",
          "imageUrl": kLottieSuccess,
          "buttonText": "Ok",
          'onPressed': () {
            GoRouter.of(context).pop();
            GoRouter.of(context).pop();
          },
          'isLottie': true,
        });
      }
      log.d(response);
    } catch (e) {
      log.e("Exception caught in FeedBackViewModel/sendFeedback");
      log.e(e);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  toggleEmoji(index) {
    log.d(index);
    rating = index;
    selectedEmojiIndex = index;
    notifyListeners();
  }
}
