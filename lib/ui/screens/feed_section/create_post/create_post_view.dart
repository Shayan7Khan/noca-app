import 'package:cached_network_svg_image/cached_network_svg_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/custom_widgets/other/triangle_shape.dart';
import 'package:noca/ui/screens/feed_section/create_post/create_post_vm.dart';
import 'package:noca/ui/screens/feed_section/create_post/widgets/bottom_menu.dart';
import 'package:noca/ui/screens/feed_section/create_post/widgets/expiry_time_widget.dart';
import 'package:noca/ui/screens/feed_section/create_post/widgets/visibility_menu.dart';
import 'package:provider/provider.dart';

//T0d0: Fix linter issues (camelCase and spellings)
//T0d0: use class widgets instead of functional widgets
class CreatePostView extends StatelessWidget {
  const CreatePostView({super.key});
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => CreatePostViewModel(context),
      child: Consumer<CreatePostViewModel>(
        builder: (context, viewModel, child) => CustomProgressIndicator(
          isLoading: viewModel.state == ViewState.busy,
          child: Scaffold(
            backgroundColor: kBackgroundColor,
            appBar: _appBar(viewModel, context),
            bottomSheet: DraggableScrollableSheet(
                controller: viewModel.draggableScrollableController,
                expand: false,
                initialChildSize: .4,
                minChildSize: 0.2, // Minimum height (12% of screen height)
                maxChildSize: .40, // Maximum height (45% of screen height)
                builder:
                    (BuildContext context, ScrollController scrollController) {
                  return SingleChildScrollView(
                    controller: scrollController,
                    child: const PostOptions(),
                  ); // Your bottom sheet widget
                }),
            body: SizedBox(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              child: Column(
                children: [
                  ///user profile data
                  buildProfileSection(viewModel),

                  ///textfield
                  buildTexFieldSection(viewModel, context),

                  Spacer(),

                  ///create button
                  buildCustomButton(viewModel),
                  SizedBox(height: 300),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  AppBar _appBar(CreatePostViewModel viewModel, BuildContext context) {
    return AppBar(
      backgroundColor: kWhiteColor,
      elevation: 0,
      shadowColor: kWhiteColor,
      surfaceTintColor: kWhiteColor,
      actions: [SizedBox(width: 50.w)],
      leading: IconButton(
          visualDensity: const VisualDensity(vertical: -4),
          padding: EdgeInsets.zero,
          onPressed: () => handleBackButton(viewModel, context),
          icon: Image.asset(kCrossImage,
              width: 20.w, height: 20.h, color: kSquidInkColor)),
      title: Center(
        child: Text(
          "Create an Invite",
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontSize: 14.sp),
        ),
      ),
    );
  }

  handleBackButton(CreatePostViewModel viewModel, BuildContext context) {
    if (viewModel.draggableScrollableController.isAttached) {
      viewModel.draggableScrollableController.reset();
    }

    if (viewModel.visibilityOptions?.options.isNotEmpty ?? false) {
      ///
      GoRouter.of(context).pop(viewModel.visibilityOptions?.options
          .validateNull[viewModel.selectedVisibleIndex - 1].name);
    } else {
      GoRouter.of(context).pop();
    }
  }

  Widget buildCustomButton(CreatePostViewModel model) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
      child: CustomButton(
        onPressed: model.isButtonEnabled &&
                model.isVisibilityLoaded &&
                model.isPostTypeLoaded
            ? () async {
                await model.requestPostCreation();
              }
            : null,
        text: "Create an Invite",
        textColor: model.isButtonEnabled ? kWhiteColor : kPhilipineGreyColor,
        bgColor: model.isButtonEnabled ? kCoralColor : kLightSilverColor,
      ),
    );
  }

  Widget buildTexFieldSection(CreatePostViewModel model, context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(25.w, 10.h, 20.w, 10.h),
      child: TextFormField(
        minLines: 2,
        style: body1TextStyle,
        cursorColor: kCoralColor,
        maxLines: 8,
        maxLength: 500,
        controller: model.eventDescriptionCtrl,
        textCapitalization: TextCapitalization.sentences,
        enableSuggestions: true,
        keyboardType: TextInputType.multiline,
        onChanged: (val) {
          model.postBody.description = val;
          model.toggleButton();
        },
        decoration: InputDecoration(
          hintText: "$kHangoutText${model.authService.userProfile?.firstName}?",
          hintStyle: const TextStyle(color: kGreyTextColor),
          border: _inputBorder(context).border,
          enabledBorder: _inputBorder(context).border,
          focusedBorder: _inputBorder(context).border,
        ),
      ),
    );
  }

  Widget buildProfileSection(CreatePostViewModel model) {
    User? userProfile = model.authService.userProfile;
    return ListTile(
        contentPadding: EdgeInsets.only(left: 25.w, top: 20.h, right: 25.w),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: NetworkImageWidget(
            url: userProfile?.imageUrl ?? "",
            height: 32.h,
            width: 32.w,
          ),
        ),
        title: Text(
          model.authService.userProfile?.firstName?.capitalizeFirst ??
              " ${(userProfile?.lastName?.capitalizeFirst ?? "").trim()}",
          style: titleTextStyle,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            model.isVisibilityLoaded
                ? PostVisibilityMenu(model: model)
                : SizedBox(
                    width: 40.w,
                    height: 40.h,
                    child:
                        SpinKitFadingCircle(color: kPrimaryColor, size: 30.sp),
                  ),
          ],
        ));
  }

  Widget buildHeader(CreatePostViewModel model, BuildContext context) {
    return Container(
      height: 105.h,
      padding: EdgeInsets.only(left: 20.w, bottom: 17.h),
      decoration: const BoxDecoration(color: kWhiteColor),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
              visualDensity: const VisualDensity(vertical: -4),
              padding: EdgeInsets.zero,
              onPressed: () {
                if (model.visibilityOptions?.options.isNotEmpty ?? false) {
                  ///
                  GoRouter.of(context).pop(model.visibilityOptions?.options
                      .validateNull[model.selectedVisibleIndex - 1].name);
                } else {
                  GoRouter.of(context).pop();
                }
              },
              icon: Image.asset(kCrossImage,
                  width: 20.w, height: 20.h, color: kSquidInkColor)),
          SizedBox(width: 60.w),
          Text(
            "Create an Invite",
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontSize: 14.sp),
          ),
        ],
      ),
    );
  }

  InputDecorationTheme _inputBorder(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.copyWith(border: InputBorder.none);
}

class BottomMenu extends StatelessWidget {
  const BottomMenu(
      {super.key,
      this.imageUrl,
      this.isIncludeIcon,
      this.title,
      this.subtitle,
      required this.model});
  final String? title;
  final String? imageUrl;
  final dynamic isIncludeIcon;
  final dynamic subtitle;
  final CreatePostViewModel model;
  @override
  Widget build(BuildContext context) {
    // bool isDevicePixelLarge = MediaQuery.of(context).devicePixelRatio > 2;
    return Consumer<CreatePostViewModel>(
      builder: (context, model, child) => ListTile(
          contentPadding: EdgeInsets.fromLTRB(25.w, 3.h, 20.w, 10.h),
          leading: Image(
              image: AssetImage(imageUrl.validateNull),
              width: 20.w,
              height: 20.h,
              color: const Color(0xff546A79)),
          horizontalTitleGap: 22.w,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title.validateNull,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (subtitle == kTimeText && model.isMoreOptionExplored) ...[
                    SizedBox(width: 5.w),
                    Text(
                      "( ${DateFormat('MMM d, yyyy - h:mm a').format(model.expiryTimeSet)} )",
                      // "( 15 Jan, 2024 - 5:00 PM )",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 12.sp,
                          color: kPrimaryColor,
                          height: 14.sp / 12.sp,
                          fontWeight: FontWeight.w600),
                    ),
                  ]
                ],
              ),
              SizedBox(height: subtitle == kTimeText ? 12.h : 5.h),
              if (subtitle != null)
                subtitle == kTimeText
                    ? _buildExpireTimeWidget(model, context)
                    : _buildSubTItleWIdget(context),
            ],
          ),
          trailing: isIncludeIcon
              ? model.isPostTypeLoaded
                  ? _buildPostTypeDropDown2()
                  : SizedBox(
                      width: 30.w,
                      height: 30.h,
                      child: SpinKitFadingCircle(
                        color: kPrimaryColor,
                        size: 20.sp,
                      ),
                    )
              : null),
    );
  }

  Widget _buildSubTItleWIdget(context) {
    return Text(
      subtitle ?? "",
      style: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(fontWeight: FontWeight.w600),
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );
  }

  Widget _buildExpireTimeWidget(
      CreatePostViewModel model, BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ExpiryTimeWidget(
          time: '1 hour',
          onTap: () {
            model.toggleExpiryTime(1);
          },
          textColor:
              model.expiryIndexSelected == 1 ? kWhiteColor : kGreyTextColor,
          backColor: model.expiryIndexSelected == 1
              ? kCaribbeanCurrentColor
              : kCyanBlueColor,
        ),
        // SizedBox(width: 5.h),
        ExpiryTimeWidget(
          time: '24 hours',
          onTap: () {
            model.toggleExpiryTime(2);
          },
          textColor:
              model.expiryIndexSelected == 2 ? kWhiteColor : kGreyTextColor,
          backColor: model.expiryIndexSelected == 2
              ? kCaribbeanCurrentColor
              : kCyanBlueColor,
        ),
        // SizedBox(width: 5.h),
        ExpiryTimeWidget(
          time: '3 days',
          onTap: () {
            model.toggleExpiryTime(3);
          },
          textColor:
              model.expiryIndexSelected == 3 ? kWhiteColor : kGreyTextColor,
          backColor: model.expiryIndexSelected == 3
              ? kCaribbeanCurrentColor
              : kCyanBlueColor,
        ),
        // SizedBox(width: 5.h),
        ExpiryTimeWidget(
          time: "Custom",
          onTap: () {
            ///DateDialog
            model.toggleExpiryTime(4);
            _selectDateOfBirth(context);
          },
          textColor:
              model.expiryIndexSelected == 4 ? kWhiteColor : kGreyTextColor,
          backColor: model.expiryIndexSelected == 4
              ? kCaribbeanCurrentColor
              : kCyanBlueColor,
        ),
      ],
    );
  }

  _selectDateOfBirth(context) {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 180)),
      builder: (context, child) => Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kCoralColor, // header background color
              onPrimary: kNileBlueColor, // header text color
              onSurface: kBlackColor, // body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: kCoralColor, // button text color
              ),
            ),
          ),
          child: child!),
    ).then((date) async {
      ///first get date

      if (date == null) return;

      ///then get time
      TimeOfDay? time = await _getTimePicker(context);
      if (time == null) return;

      ///get dateTime object from date and time selected
      DateTime dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );

      model.log.d(dateTime);
      model.expiryTimeSet = dateTime;
      model.notifyListeners();

      ///convert to SinceEpoch
      int customDate = dateTime.millisecondsSinceEpoch;

      ///date added
      model.postBody.expiryAt = "${(customDate ~/ 1000).toInt()}";
      model.log.d(model.postBody.expiryAt);
    });
  }

  // Widget _buildPostTypeDropDown() {
  //   return DropdownButtonHideUnderline(
  //     child: DropdownButton<String>(
  //       iconEnabledColor: kBlackColor,
  //       icon: const Visibility(
  //         visible: true,
  //         child: Icon(Icons.keyboard_arrow_down_outlined),
  //       ),
  //       items: model.postTypeRes == null
  //           ? []
  //           : model.postTypeRes?.postType.validateNull
  //               .map((PostTypeModel? value) {
  //               return DropdownMenuItem<String>(
  //                 value: value?.name ?? "",
  //                 child: Text((value?.name ?? "").validateNull),
  //               );
  //             }).toList(),
  //       onChanged: (val) {
  //         model.togglePostType(val);
  //       },
  //     ),
  //   );
  // }

  Widget _buildPostTypeDropDown2() {
    return PopupMenuButton(
        splashRadius: 0,
        color: kWhiteColor,
        position: PopupMenuPosition.under,
        onSelected: (val) {
          int index = int.parse(val.toString());
          model.togglePostType(
              model.postTypeRes?.postType?.validateNull[index - 1].name);
          (model.postTypeRes?.postType)?.forEach((element) {
            element.isSelect = false;
          });
          model.notifyListeners();
          (model.postTypeRes?.postType).validateNull[index - 1].isSelect = true;
        },
        constraints: BoxConstraints(maxWidth: 187.w),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
          Radius.circular(10.r),
        )),
        initialValue: 0,
        iconSize: 90.h,
        offset: const Offset(0, 0),
        child: const Visibility(
          visible: true,
          child: Icon(Icons.keyboard_arrow_down_outlined),
        ),
        itemBuilder: (BuildContext context) => <PopupMenuEntry>[
              PopupMenuItem(
                padding: EdgeInsets.zero,
                height: 20.h,
                child: Stack(
                  alignment: AlignmentDirectional.center,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: -16.h,
                      right: 10,
                      child: CustomPaint(
                          size: Size(15.0, 10.h),
                          painter: TrianglePainter(
                            strokeColor: kGreyTextColor,
                            strokeWidth: 10,
                            paintingStyle: PaintingStyle.fill,
                          )),
                    ),
                    Positioned(
                      top: -8,
                      child: Container(
                        height: 18.h,
                        width: 187.w,
                        decoration: BoxDecoration(
                            color: kGreyTextColor,
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(10.r),
                                topRight: Radius.circular(10.r))),
                      ),
                    ),
                    Container(
                      height: 30.h,
                      width: 187.w,
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      margin: EdgeInsets.zero,
                      decoration: BoxDecoration(
                        color: kGreyTextColor,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(5.r),
                          topRight: Radius.circular(5.r),
                        ),
                      ),
                      child: Text(
                        'Post Type ',
                        style: bodyTextStyle1.copyWith(fontSize: 12.sp),
                      ),
                    ),
                  ],
                ),
              ),
              for (var i = 0;
                  i < (model.postTypeRes?.postType ?? []).length;
                  i++) ...[
                popUpMenuPostVisibility(i, model, context),
                const PopupMenuDivider(
                  height: 0,
                ),
              ]
            ]);
  }

  PopupMenuItem<dynamic> popUpMenuPostVisibility(
      int i, CreatePostViewModel model, context) {
    return PopupMenuItem(
      value: i + 1,
      enabled: true,
      padding: EdgeInsets.zero,
      height: 30.h,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        decoration: BoxDecoration(
          // border: Border.all(color: kBotticelliColor),
          color: (model.postTypeRes?.postType).validateNull[i].isSelect
              ? kBotticelliColor
              : kWhiteColor,
        ),
        height: 30.h,
        width: 187.w,
        child: Row(
          children: [
            ///
            CachedNetworkSVGImage(
              model.postTypeRes?.postType.validateNull[i].imageUrl ?? "",
              placeholderBuilder: (BuildContext context) => const SizedBox(),
              width: 20.w,
              height: 20.h,
            ),

            ///
            // Image.network(
            //   model.visibilityOptions!.options.validateNull[i].icon ?? "",
            //   width: 12.w,
            //   height: 12.h,
            //   errorBuilder: (context, error, stackTrace) => const SizedBox(),
            // ),
            SizedBox(width: 10.w),
            Text(
              model.postTypeRes?.postType.validateNull[i].name ?? "",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 10.sp,
                    color: kBlackColor,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            Expanded(child: Container()),
            (model.postTypeRes?.postType).validateNull[i].isSelect
                ? Icon(
                    Icons.check,
                    color: kCaribbeanCurrentColor,
                    size: 14.h,
                  )
                : Container(),
          ],
        ),
      ),
    );
  }

  _getTimePicker(context) async {
    TimeOfDay? time = await showTimePicker(
      initialTime: TimeOfDay.now(),
      context: context,
      builder: (context, child) => Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kCoralColor, // header background color
              onPrimary: kNileBlueColor, // header text color
              onSurface: kBlackColor, // body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: kCoralColor, // button text color
              ),
            ),
          ),
          child: child!),
    );
    return time;
  }
}
