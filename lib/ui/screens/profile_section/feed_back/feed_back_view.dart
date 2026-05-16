import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/profile_section/feed_back/feed_back_view_model.dart';
import 'package:provider/provider.dart';

import '../../../custom_widgets/buttons/elevated_button.dart';

class FeedBackView extends StatelessWidget {
  const FeedBackView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => FeedBackViewModel(context),
      child: Consumer<FeedBackViewModel>(
        builder: (context, model, child) => CustomProgressIndicator(
          isLoading: model.state == ViewState.busy,
          child: Scaffold(
            backgroundColor: kBackgroundColor,
            body: SingleChildScrollView(
              child: Column(
                children: [
                  // const CustomSearchBar(),
                  Container(
                    height: 60.h,
                    width: MediaQuery.of(context).size.width,
                    color: kWhiteColor,
                  ),
                  Container(
                    decoration: BoxDecoration(
                        color: kWhiteColor,
                        borderRadius: BorderRadius.circular(8.r)),
                    margin: EdgeInsets.all(14.h),
                    padding: EdgeInsets.only(
                        left: 18.w, top: 21.h, right: 18, bottom: 16.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        buildHeader(context),
                        21.0.heightSizeBox,
                        Text(
                          "How do you feel about your experience here?",
                          style: bodyTextStyle.copyWith(
                            color: kCadetGreyColor,
                          ),
                        ),
                        12.0.heightSizeBox,

                        //  FEEDBACK
                        Container(
                          width: 309.w,
                          margin: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 10.h),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              buildEmojiWidget("😩", 35, 1, model),
                              buildEmojiWidget("😟", 35, 2, model),
                              buildEmojiWidget("😐", 35, 3, model),
                              buildEmojiWidget("😊", 35, 4, model),
                              buildEmojiWidget("😄", 35, 5, model),
                            ],
                          ),
                        ),

                        18.0.heightSizeBox,
                        buildReviewTextFieldWidget(model),
                        22.0.heightSizeBox,
                        buildFeedBackButtonWidget(model)
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Row buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          padding: EdgeInsets.only(right: 0.w),
          onPressed: () {
            GoRouter.of(context).pop();
          },
          icon: const Icon(Icons.arrow_back_ios, size: 16),
        ),
        Text(
          "Send Feedback",
          style: bodyTextStyle.copyWith(
            color: kNileBlueColor,
            fontSize: 18.sp,
          ),
        ),
      ],
    );
  }

  Widget buildFeedBackButtonWidget(FeedBackViewModel model) {
    return CustomButton(
      bgColor: kCoralColor,
      textColor: kWhiteColor,
      onPressed: () => model.sendFeedback(),
      text: 'Send Feedback',
    );
  }

  Widget buildReviewTextFieldWidget(FeedBackViewModel model) {
    return Container(
      height: 300.h,
      width: 311.w,
      decoration: BoxDecoration(
        color: kBackgroundColor,
        border: Border.all(color: kGreyTextColor.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: TextFormField(
        focusNode: model.focusNode,
        cursorColor: kCoralColor,
        controller: model.detailsCtrl,
        maxLines: 15,
        decoration: const InputDecoration(
          hintText: "Please share more details",
          hintStyle: TextStyle(color: kGreyTextColor, fontSize: 15),
          border: OutlineInputBorder(borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget buildEmojiWidget(
      String emoji, double size, int emojiIndex, FeedBackViewModel model) {
    return GestureDetector(
        onTap: () => model.toggleEmoji(emojiIndex),
        child: Text(
          emoji,
          style: bodyTextStyle.copyWith(
              fontSize:
                  model.selectedEmojiIndex == emojiIndex ? 50.sp : size.sp),
        ));
  }
}
