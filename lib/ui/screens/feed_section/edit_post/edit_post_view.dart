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
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';

import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/buttons/outline_button.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/custom_widgets/other/triangle_shape.dart';
import 'package:noca/ui/screens/feed_section/create_post/widgets/expiry_time_widget.dart';
import 'package:noca/ui/screens/feed_section/edit_post/edit_post_view_model.dart';
import 'package:provider/provider.dart';

class EditPostView extends StatelessWidget {
  EditPostView({super.key, required this.post});
  final PostModel post;
  final DraggableScrollableController _scrollController =
      DraggableScrollableController();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => EditPostViewModel(post, context),
      child: Consumer<EditPostViewModel>(
        builder: (context, model, child) => CustomProgressIndicator(
          isLoading: model.state == ViewState.busy,
          child: Scaffold(
            backgroundColor: kBackgroundColor,
            appBar: appBar(context),
            bottomSheet: DraggableScrollableSheet(
                controller: _scrollController,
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
            body: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ///user profile data
                buildProfileSection(model),

                ///textfield
                buildTexFieldSection(model, context),

                Spacer(),

                ///create button
                buildCustomButton(model),
                SizedBox(height: 300),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppBar appBar(BuildContext context) {
    return AppBar(
      backgroundColor: kWhiteColor,
      elevation: 0,
      surfaceTintColor: kWhiteColor,
      actions: [SizedBox(width: 50.w)],
      leading: IconButton(
          visualDensity: const VisualDensity(vertical: -4),
          padding: EdgeInsets.zero,
          onPressed: () {
            GoRouter.of(context).pop();
          },
          icon: Image.asset(kCrossImage,
              width: 20.w, height: 20.h, color: kSquidInkColor)),
      title: Center(
        child: Text(
          "Edit an Invite",
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontSize: 14.sp),
        ),
      ),
    );
  }

  Widget buildCustomButton(EditPostViewModel model) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h, left: 20.w, right: 20.w),
      child: CustomButton(
          onPressed:
              //  model.isButtonEnabled
              //     ?
              () async {
            await model.updatePost();
          },
          // : null,
          text: "Update Invite",
          bgColor:
              // model.isButtonEnabled ?
              kCoralColor,
          // : kCharcoalColor,
          textColor:
              //  model.isButtonEnabled ?
              kWhiteColor
          // :
          //  kLinkWaterColor,
          ),
    );
  }

  Widget buildTexFieldSection(EditPostViewModel model, context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(25.w, 10.h, 19.w, 20.h),
      child: TextFormField(
        minLines: 6,
        style: body1TextStyle,
        cursorColor: kCoralColor,
        maxLines: 11,
        maxLength: 500,
        textInputAction: TextInputAction.done,
        autofocus: true,
        controller: model.postDescriptionCtrl,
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

  Widget buildProfileSection(EditPostViewModel model) {
    User? user = model.authService.userProfile;
    return ListTile(
        contentPadding: EdgeInsets.only(left: 25.w, top: 20.h, right: 25.w),
        // contentPadding: EdgeInsets.only(left: 25.w, top: 20.h, right: 35),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: NetworkImageWidget(
            url: (user?.imageUrl ?? "").validateNull,
            height: 40.h,
            width: 40.w,
          ),
        ),
        title: Text(
          "${(user?.firstName?.capitalize ?? "").trim()} ${(user?.lastName?.capitalize ?? "").trim()}",
          style: titleTextStyle,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            model.isVisibilityLoaded
                ? PostVisibilityMenu()
                : SizedBox(
                    width: 40.w,
                    height: 40.h,
                    child:
                        SpinKitFadingCircle(color: kPrimaryColor, size: 30.sp),
                  ),
          ],
        ));
  }

  Widget buildHeader(EditPostViewModel model, context) {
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
              onPressed: () => GoRouter.of(context).pop(),
              icon: Image(
                image: const AssetImage(kCrossImage),
                width: 20.w,
                height: 20.h,
                color: kSquidInkColor,
              )),
          SizedBox(width: 60.w),
          Text(
            "Edit an Invite",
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

class PostVisibilityMenu extends StatelessWidget {
  const PostVisibilityMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EditPostViewModel>(
      builder: (context, model, child) => PopupMenuButton(
        splashRadius: 0,
        color: kWhiteColor,
        position: PopupMenuPosition.under,
        onSelected: (val) {
          int index = int.parse(val.toString());
          model.log.w("selected index is  ====> $index");
          model.toggleVisibleOptions(index - 1);
          model.setPostVisibilityIndex(index - 1);

          ///
          model.postBody.fkPostVisibilityOptionId =
              model.visibilityOptions?.options?[index - 1].id ?? 0;
          // log.w("@postBody.fkPostVisibilityOptionId");
          // log.w(postBody.fkPostVisibilityOptionId);
        },
        constraints: BoxConstraints(maxWidth: 150.w),
        padding: EdgeInsets.all(0.h),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
          Radius.circular(10.r),
        )),
        itemBuilder: (context) => <PopupMenuEntry>[
          PopupMenuItem(
            padding: EdgeInsets.zero,
            height: 30.h,
            child: Stack(
              alignment: AlignmentDirectional.center,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -16.h,
                  right: 40,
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
                    width: 150.w,
                    decoration: BoxDecoration(
                        color: kGreyTextColor,
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10.r),
                            topRight: Radius.circular(10.r))),
                  ),
                ),
                Container(
                  height: 30.h,
                  width: 168.w,
                  padding: EdgeInsets.symmetric(horizontal: 13.w),
                  margin: EdgeInsets.zero,
                  decoration: BoxDecoration(
                    color: kGreyTextColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(5.r),
                      topRight: Radius.circular(5.r),
                    ),
                  ),
                  child: Text(
                    'Only visible to ',
                    style: bodyTextStyle1.copyWith(fontSize: 12.sp),
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0;
              i < model.visibilityOptions!.options.validateNull.length;
              i++)
            popUpMenuPostVisibility(i, model),
        ],
        initialValue: 0,
        iconSize: 90.h,
        offset: const Offset(0, 15),
        child: (((model.visibilityOptions?.options ?? []).isEmpty))
            ? const SpinKitFadingCircle(color: kPrimaryColor, size: 30)
            : CustomOutlineButton(
                isSvgNetworkImage: true,
                buttonBackgroundColor: kBotticelliColor,
                imageUrl: model.visibilityOptions
                    ?.options?[model.selectedVisibleIndex].icon,
                includeBorder: false,
                isNetworkImage: true,
                message: model.visibilityOptions?.options
                    .validateNull[model.selectedVisibleIndex].name,
                height: model.selectedVisibleIndex == 1 ? 36.w : 40.h,
                // width: model.selectedVisibleIndex == 1 ? 90.w : 120.w,
              ),
      ),
    );
  }

  PopupMenuItem<dynamic> popUpMenuPostVisibility(
      int i, EditPostViewModel model) {
    return PopupMenuItem(
      value: i + 1,
      enabled: true,
      height: 30.h,
      padding: EdgeInsets.zero,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        height: 30.h,
        width: 180.w,
        color: model.visibilityOptions!.options.validateNull[i].isSelect
            ? kBotticelliColor
            : kWhiteColor,
        child: Row(
          children: [
            ///
            CachedNetworkSVGImage(
              model.visibilityOptions?.options.validateNull[i].icon ?? "",
              placeholderBuilder: (BuildContext context) => const SizedBox(),
              width: 12.w,
              height: 12.h,
              // ignore: deprecated_member_use
              color: kAudienceMenuTextColor,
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
              model.visibilityOptions!.options.validateNull[i].name ?? "",
              style: audienceMenuTextStyle,
            ),
            Expanded(child: Container()),
            model.visibilityOptions!.options.validateNull[i].isSelect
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
}

class PostOptions extends StatelessWidget {
  const PostOptions({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EditPostViewModel>(
      builder: (context, model, child) {
        final bottomMenus = [
          // model.isPostTypeLoaded
          //     ?
          _buildPostTypeDropDown2(model),
          // : SizedBox(
          //     width: 30.w,
          //     height: 30.h,
          //     child: SpinKitFadingCircle(
          //       color: kPrimaryColor,
          //       size: 20.sp,
          //     ),
          //   ),
          // BottomMenu(
          //   title: 'Post Type',
          //   imageUrl: kPostImage,
          //   isIncludeIcon: true,
          //   subtitle: model.postTypeName,
          //   model: model,
          // ),
          const Divider(
            height: 0,
            color: kCyanBlueColor,
          ),
          GestureDetector(
            onTap: () {
              model.getLocationAddress();
            },
            child: BottomMenu(
              title: 'Location',
              imageUrl: kLocationImage,
              isIncludeIcon: false,
              subtitle: model.pinLocation.address.validateNull.trim(),
              model: model,
            ),
          ),
          const Divider(
            height: 0,
            color: kCyanBlueColor,
          ),
          model.isMoreOptionExplored
              ? BottomMenu(
                  title: 'Set Expiration',
                  imageUrl: kCalenderImage,
                  isIncludeIcon: false,
                  subtitle: kTimeText,
                  model: model)
              : InkWell(
                  onTap: () {
                    model.toggleMoreOption();
                  },
                  child: BottomMenu(
                      title: 'More',
                      imageUrl: kMoreImage,
                      isIncludeIcon: false,
                      subtitle: ' ',
                      model: model)),
        ];

        return Container(
          width: 375.w,
          // height: 234.h,
          decoration: BoxDecoration(
            color: kWhiteColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30.r),
              topRight: Radius.circular(30.r),
            ),
          ),
          child: Column(
            children: [
              _buildDivider(),
              ...bottomMenus,
            ],
          ),
        );
      },
    );
  }

  Widget _buildPostTypeDropDown2(EditPostViewModel model) {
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
      offset: const Offset(100, -20),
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
      ],
      child: BottomMenu(
        title: 'Post Type',
        imageUrl: kPostImage,
        isIncludeIcon: true,
        subtitle: model.postTypeName,
        model: model,
      ),
    );
  }

  PopupMenuItem<dynamic> popUpMenuPostVisibility(
      int i, EditPostViewModel model, context) {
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

  Widget _buildDivider() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10.h),
      height: 5.h,
      width: 40.w,
      decoration: const BoxDecoration(color: kPlatinumColor),
    );
  }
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
  final EditPostViewModel model;
  @override
  Widget build(BuildContext context) {
    String timestamp = model.currentExpireTime.toString();
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(
        int.tryParse(timestamp) ?? 0 * 1000);
    String formattedTime = DateFormat('yyyy-MM-dd hh:mm a').format(dateTime);

    return Consumer<EditPostViewModel>(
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
                      "( $formattedTime)",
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
              ? Icon(Icons.keyboard_arrow_down_outlined)
              // _buildPostTypeDropDown()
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

  Widget _buildExpireTimeWidget(EditPostViewModel model, BuildContext context) {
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

      ///convert to SinceEpoch
      int customDate = dateTime.millisecondsSinceEpoch;

      ///date added
      model.currentPostExpireTime(customDate.toString());
      model.postBody.expiryAt = "${(customDate ~/ 1000).toInt()}";
      model.log.d(model.postBody.expiryAt);
      model.notifyListeners();
    });
  }

  // Widget _buildPostTypeDropDown() {
  //   return DropdownButtonHideUnderline(
  //     child: DropdownButton<String>(
  //       iconEnabledColor: kBlackColor,
  //       icon: const Visibility(
  //           visible: true, child: Icon(Icons.keyboard_arrow_down_outlined)),
  //       items: model.postTypeRes == null
  //           ? []
  //           : (model.postTypeRes?.postType ?? []).map((PostTypeModel? value) {
  //               return DropdownMenuItem<String>(
  //                 value: value!.name,
  //                 child: Text(value.name.validateNull),
  //               );
  //             }).toList(),
  //       onChanged: (val) {
  //         model.setPostType(val);
  //       },
  //     ),
  //   );
  // }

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
