import 'package:cached_network_svg_image/cached_network_svg_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/interest_model.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/heading_widget.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/profile_section/edit_profile/edit_profile_view_model.dart';

//T0d0: Use class widgets instead of functional widgets
class InterestsDialog extends StatefulWidget {
  const InterestsDialog({
    super.key,
    required this.interestListItemsLocally,
    required this.selectedInterestsListFromList,
    required this.viewModel,
  });
  final List<InterestModel> interestListItemsLocally;
  final List<InterestModel> selectedInterestsListFromList;
  final EditProfileViewModel viewModel;

  @override
  State<InterestsDialog> createState() => _InterestsDialogState();
}

class _InterestsDialogState extends State<InterestsDialog> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  List<InterestModel> interestListItemsLocally = [];
  List<InterestModel> selectedInterestsListFromList = [];

  @override
  void initState() {
    // print("init called");
    init();
    super.initState();
  }

  init() async {
    for (var element in widget.interestListItemsLocally) {
      // print("element.itemSelect = ${element.itemSelect}");
      final newElement = InterestModel(
        id: element.id,
        title: element.title,
        imageUrl: element.imageUrl,
        createdAt: element.createdAt,
        updatedAt: element.updatedAt,
      );
      newElement.itemSelect = element.itemSelect;
      interestListItemsLocally.add(newElement);
    }

    for (InterestModel element in widget.selectedInterestsListFromList) {
      final newElement =
          // element.copy(element);
          InterestModel(
              id: element.id,
              title: element.title,
              imageUrl: element.imageUrl,
              createdAt: element.createdAt,
              updatedAt: element.updatedAt);
      newElement.itemSelect = element.itemSelect;
      selectedInterestsListFromList.add(newElement);
    }

    // interestListItemsLocally = [...widget.interestListItemsLocally];
    // selectedInterestsListFromList = [...widget.selectedInterestsListFromList];
    // print('interestListItemsLocally: ${interestListItemsLocally.length}');
    // print(
    //     'selectedInterestsListFromList: ${selectedInterestsListFromList.length}');
  }

  @override
  dispose() {
    super.dispose();
    // print("dispose");
    // selectedInterestsListFromList.clear();
    // interestListItemsLocally.clear();
  }

  @override
  Widget build(BuildContext context) {
    return CustomProgressIndicator(
      isLoading: widget.viewModel.state == ViewState.busy,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.84,
        // margin:
        // EdgeInsets.only(left: 20.w, bottom: 20.h, top: 35.h, right: 20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
                padding: EdgeInsets.only(left: 240.w, top: 15.h),
                child: IconButton(
                    onPressed: () {
                      // viewModel.widget.selectedInterestsListFromList.clear();
                      // widget.selectedInterestsListFromList.clear();
                      // widget.viewModel.notifyListeners();
                      // setState(() {});
                      // widget.viewModel.widget.selectedInterestsListFromList.clear();
                      // widget.viewModel.widget.selectedInterestsListFromList = [];
                      // widget.viewModel.interestList = originalInterestListItems;
                      // widget.viewModel.notifyListeners();
                      GoRouter.of(context).pop();
                    },
                    icon: Image(
                      image: const AssetImage(kCrossImage),
                      width: 20.w,
                      height: 20.h,
                    ))),
            SizedBox(height: 0.h),
            const HeadingWidget(text: kSelectInterest),
            SizedBox(height: 15.h),
            !widget.viewModel.isInterestDataLoaded
                ? Container()
                : Expanded(
                    flex: 13,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: GridView.count(
                        physics: const BouncingScrollPhysics(),
                        shrinkWrap: true,
                        mainAxisSpacing: 3,
                        crossAxisCount: 3,
                        childAspectRatio: .84,
                        children: List.generate(
                          interestListItemsLocally.length,
                          (index) => GestureDetector(
                            onTap: () {
                              // print(widget.selectedInterestsListFromList.length);
                              // print(interestListItemsLocally[index].id);

                              setState(() {
                                ///if already selected
                                if (interestListItemsLocally[index]
                                    .itemSelect) {
                                  ///1.unselect flag
                                  interestListItemsLocally[index].itemSelect =
                                      !interestListItemsLocally[index]
                                          .itemSelect;

                                  ///2.remove from selected list
                                  selectedInterestsListFromList.removeWhere(
                                      (element) =>
                                          element.id ==
                                          interestListItemsLocally[index].id);
                                } else {
                                  ///remove from list
                                  interestListItemsLocally[index].itemSelect =
                                      !interestListItemsLocally[index]
                                          .itemSelect;

                                  ///2.add in the selected list
                                  selectedInterestsListFromList
                                      .add(interestListItemsLocally[index]);
                                }
                              });
                              // print(widget
                              //     .viewModel.interestList[index].itemSelect);
                              // print(
                              //     'ViewModels data: ${widget.viewModel.interestList[index].itemSelect}');
                              // print(
                              //     "Local data : ${interestListItemsLocally[index].itemSelect}");
                              // print(identical(
                              //     widget.viewModel.interestList[index],
                              //     interestListItemsLocally[index]));
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  height: 60.h,
                                  width: 60.w,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 14.w, vertical: 14.h),
                                  decoration: BoxDecoration(
                                    // shape: BoxShape.circle,
                                    borderRadius: BorderRadius.circular(18.r),
                                    border: Border.all(
                                        color: interestListItemsLocally[index]
                                                .itemSelect
                                            ? const Color(0xffF3845D)
                                            : kItemGreyColor),
                                    color: interestListItemsLocally[index]
                                            .itemSelect
                                        ? kCoralColor.withValues(alpha: 0.1)
                                        : kGreyColor.withValues(alpha: 0.2),
                                  ),
                                  child: ClipRect(
                                      child: CachedNetworkSVGImage(
                                    // svgPath: interests.svgPath.validateNull,
                                    interestListItemsLocally[index]
                                        .imageUrl
                                        .validateNull,
                                    height: 35.h,
                                    width: 35.w,
                                  )),
                                ),
                                SizedBox(height: 5.h),
                                Text(
                                  interestListItemsLocally[index]
                                      .title
                                      .validateNull,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontSize: 12.sp,
                                        // fontWeight: FontWeight.w400,
                                        color: interestListItemsLocally[index]
                                                .itemSelect
                                            ? const Color(0xffF3845D)
                                            : kGunMetalColor,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          // _buildInterestItem(
                          //   onTap: () {
                          //     // print(widget.selectedInterestsListFromList.length);
                          //     print(interestListItemsLocally[index].id);
                          //     setState(() {
                          //       ///if already selected
                          //       if (interestListItemsLocally[index]
                          //           .itemSelect) {
                          //         ///1.unselect flag
                          //         interestListItemsLocally[index].itemSelect =
                          //             false;
                          //         ///2.remove from selected list
                          //         widget.selectedInterestsListFromList.removeWhere(
                          //             (element) =>
                          //                 element.id ==
                          //                 interestListItemsLocally[index].id);
                          //       } else {
                          //         ///remove from list
                          //         interestListItemsLocally[index].itemSelect =
                          //             true;
                          //         ///2.add in the selected list
                          //         widget.selectedInterestsListFromList
                          //             .add(interestListItemsLocally[index]);
                          //       }
                          //     });
                          //     print(widget
                          //         .model.interestList[index].itemSelect);
                          //     // print(originalInterestListItems[index]
                          //     //     .itemSelect);
                          //   },
                          //   model: widget.viewModel,
                          //   interests: interestListItemsLocally[index],
                          // )
                        ),
                      ),
                    ),
                  ),
            Expanded(child: Container()),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: CustomButton(
                  text: kDoneText,
                  onPressed: selectedInterestsListFromList.isEmpty
                      ? null
                      : () async {
                          GoRouter.of(context).pop();
                          widget.viewModel.setState(ViewState.busy);
                          await widget.viewModel.updateInterests(
                              selectedInterestsListFromList,
                              interestListItemsLocally);
                          Future.delayed(const Duration(seconds: 2))
                              .then((value) {
                            widget.viewModel.setState(ViewState.idle);
                          });
                        }),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  // _buildInterestItem(
  //     {required EditProfileViewModel model,
  //     required Interests interests,
  //     required void Function() onTap}) {
  //   return GestureDetector(
  //     onTap: onTap,
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.center,
  //       children: [
  //         Container(
  //           height: 60.h,
  //           width: 60.w,
  //           padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
  //           decoration: BoxDecoration(
  //             // shape: BoxShape.circle,
  //             borderRadius: BorderRadius.circular(18.r),
  //             border: Border.all(
  //                 color: interests.itemSelect
  //                     ? const Color(0xffF3845D)
  //                     : kItemGreyColor),
  //             color: interests.itemSelect
  //                 ? kCoralColor.withValues(alpha: 0.1)
  //                 : kGreyColor.withValues(alpha: 0.2),
  //           ),
  //           child: ClipRect(
  //               child: CachedNetworkSVGImage(
  //             // svgPath: interests.svgPath.validateNull,
  //             interests.imageUrl.validateNull,
  //             height: 35.h,
  //             width: 35.w,
  //           )),
  //         ),
  //         SizedBox(height: 5.h),
  //         Text(
  //           interests.title.validateNull,
  //           textAlign: TextAlign.center,
  //           style: bodyTextStyle1.copyWith(
  //               fontSize: 14.sp,
  //               fontWeight: FontWeight.w400,
  //               color: interests.itemSelect
  //                   ? const Color(0xffF3845D)
  //                   : kGunMetalColor),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
