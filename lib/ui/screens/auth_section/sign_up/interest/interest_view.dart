import 'package:flutter/material.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/custom_widgets/other/scroll_behavior_indicator.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/ui/custom_widgets/other/app_logo.dart';
import 'package:noca/ui/custom_widgets/other/sub_heading.dart';
import 'package:noca/ui/custom_widgets/common_ui/auth_ui.dart';
import 'package:noca/ui/screens/auth_section/sign_up/widgets/interest_item.dart';
import 'package:noca/ui/custom_widgets/other/heading_widget.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/screens/auth_section/sign_up/interest/interest_view_model.dart';
import 'package:noca/ui/screens/auth_section/sign_up/widgets/progress_indicator.dart';

//T0d0: Use class widgets instead of functional widgets
class InterestView extends StatelessWidget {
  const InterestView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => InterestViewModel(context),
      child: Consumer<InterestViewModel>(
        builder: (context, model, child) => AuthUi(
          child: CustomProgressIndicator(
            isLoading: model.state == ViewState.busy,
            child: Scaffold(
              body: SafeArea(
                child: Column(
                  children: <Widget>[
                    const AppLogoWidget(),
                    const HeadingWidget(text: kSelectInterest),
                    const SubHeadingWidget(text: kInterestDescription),
                    const SignUpStepWidget(stepNumber: 4, fillPercent: 1),
                    12.verticalSpace,
                    !model.isInterestDataLoaded
                        ? const Center(
                            child:
                                CircularProgressIndicator(color: kCoralColor))
                        : buildInterestList(model, context),
                    Expanded(child: Container()),
                    buildDoneButton(model),
                    // 5.0.heightSizeBox,
                    TextButton(
                        onPressed: () {
                          model.welcomeDialogue();
                        },
                        child: Text(
                          kAddLaterText,
                          style: link1TextStyle.copyWith(
                              decoration: TextDecoration.underline),
                        )),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  ///...list of interests
  buildInterestList(InterestViewModel model, BuildContext context) {
    ScrollController scrollController = ScrollController();
    return ScrollConfiguration(
      behavior: CustomScrollBehavior(),
      child: SingleChildScrollView(
        controller: scrollController,
        child: Container(
          height: MediaQuery.of(context).size.height * .5,
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: GridView.count(
            shrinkWrap: true,
            // mainAxisSpacing: 10,
            childAspectRatio: .8,
            crossAxisCount: 4,
            children: List.generate(
              model.interests.interestList.length,
              (index) {
                return InterestItem(
                  onTap: () {
                    model.addInterestsInList(
                        model.interests.interestList[index].id ?? 0);
                    model.toggleInterestItem(index);
                  },
                  model: model,
                  interests: model.interests.interestList[index],
                );
              },
              growable: true,
            ),
          ),
        ),
      ),
    );
  }

  buildDoneButton(InterestViewModel model) {
    return CustomButton(
      text: kDoneText,
      onPressed: model.selectedItems.isEmpty
          ? null
          : () async {
              await model.updateUserInterests();
            },
    );
  }
}
