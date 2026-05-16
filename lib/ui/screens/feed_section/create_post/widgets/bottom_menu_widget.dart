import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:intl/intl.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/ui/screens/feed_section/create_post/create_post_vm.dart';
import 'package:noca/ui/screens/feed_section/create_post/widgets/expiry_time_widget.dart';
import 'package:provider/provider.dart';

class PostBottomMenu extends StatelessWidget {
  const PostBottomMenu(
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
                    Expanded(
                      child: Text(
                        "( ${DateFormat('MMM d, yyyy - h:mm a').format(model.expiryTimeSet)} )",
                        // "( 15 Jan, 2024 - 5:00 PM )",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.sp,
                            color: kPrimaryColor,
                            height: 14.sp / 12.sp,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ]
                ],
              ),
              SizedBox(height: subtitle == kTimeText ? 12.h : 5.h),
              if (subtitle != null)
                subtitle == kTimeText
                    ? _buildExpireTimeWidget(model, context)
                    : _buildSubTItleWIdget(context)
            ],
          ),
          trailing: isIncludeIcon
              ? model.isPostTypeLoaded
                  ? Icon(Icons.keyboard_arrow_down_outlined)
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
    return Wrap(
      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: 10.w,
      runSpacing: 10.h,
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
        ExpiryTimeWidget(
            time: '24 hours',
            onTap: () {
              model.toggleExpiryTime(2);
            },
            textColor:
                model.expiryIndexSelected == 2 ? kWhiteColor : kGreyTextColor,
            backColor: model.expiryIndexSelected == 2
                ? kCaribbeanCurrentColor
                : kCyanBlueColor),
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
      model.postBody.expiryAt = (customDate ~/ 1000).toInt().toString();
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

  // Widget _buildPostTypeDropDown2() {
  //   return PopupMenuButton(
  //       splashRadius: 0,
  //       color: kWhiteColor,
  //       position: PopupMenuPosition.under,
  //       onSelected: (val) {
  //         int index = int.parse(val.toString());
  //         model.togglePostType(
  //             model.postTypeRes?.postType?.validateNull[index - 1].name);
  //         (model.postTypeRes?.postType)?.forEach((element) {
  //           element.isSelect = false;
  //         });
  //         model.notifyListeners();
  //         (model.postTypeRes?.postType).validateNull[index - 1].isSelect = true;
  //       },
  //       constraints: BoxConstraints(maxWidth: 187.w),
  //       padding: EdgeInsets.zero,
  //       shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.all(
  //         Radius.circular(10.r),
  //       )),
  //       initialValue: 0,
  //       iconSize: 90.h,
  //       offset: const Offset(0, 0),
  //       child: const Visibility(
  //         visible: true,
  //         child: Icon(Icons.keyboard_arrow_down_outlined),
  //       ),
  //       itemBuilder: (BuildContext context) => <PopupMenuEntry>[
  //             PopupMenuItem(
  //               padding: EdgeInsets.zero,
  //               height: 20.h,
  //               child: Stack(
  //                 alignment: AlignmentDirectional.center,
  //                 clipBehavior: Clip.none,
  //                 children: [
  //                   Positioned(
  //                     top: -16.h,
  //                     right: 10,
  //                     child: CustomPaint(
  //                         size: Size(15.0, 10.h),
  //                         painter: TrianglePainter(
  //                           strokeColor: kGreyTextColor,
  //                           strokeWidth: 10,
  //                           paintingStyle: PaintingStyle.fill,
  //                         )),
  //                   ),
  //                   Positioned(
  //                     top: -8,
  //                     child: Container(
  //                       height: 18.h,
  //                       width: 187.w,
  //                       decoration: BoxDecoration(
  //                           color: kGreyTextColor,
  //                           borderRadius: BorderRadius.only(
  //                               topLeft: Radius.circular(10.r),
  //                               topRight: Radius.circular(10.r))),
  //                     ),
  //                   ),
  //                   Container(
  //                     height: 30.h,
  //                     width: 187.w,
  //                     padding: EdgeInsets.symmetric(horizontal: 14.w),
  //                     margin: EdgeInsets.zero,
  //                     decoration: BoxDecoration(
  //                       color: kGreyTextColor,
  //                       borderRadius: BorderRadius.only(
  //                         topLeft: Radius.circular(5.r),
  //                         topRight: Radius.circular(5.r),
  //                       ),
  //                     ),
  //                     child: Text(
  //                       'Post Type ',
  //                       style: bodyTextStyle1.copyWith(fontSize: 12.sp),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             for (var i = 0;
  //                 i < (model.postTypeRes?.postType ?? []).length;
  //                 i++) ...[
  //               popUpMenuPostVisibility(i, model, context),
  //               const PopupMenuDivider(
  //                 height: 0,
  //               ),
  //             ]
  //           ]);
  // }

  // PopupMenuItem<dynamic> popUpMenuPostVisibility(
  //     int i, CreatePostViewModel model, context) {
  //   return PopupMenuItem(
  //     value: i + 1,
  //     enabled: true,
  //     padding: EdgeInsets.zero,
  //     height: 30.h,
  //     child: Container(
  //       padding: EdgeInsets.symmetric(horizontal: 8.w),
  //       decoration: BoxDecoration(
  //         // border: Border.all(color: kBotticelliColor),
  //         color: (model.postTypeRes?.postType).validateNull[i].isSelect
  //             ? kBotticelliColor
  //             : kWhiteColor,
  //       ),
  //       height: 30.h,
  //       width: 187.w,
  //       child: Row(
  //         children: [
  //           ///
  //           CachedNetworkSVGImage(
  //             model.postTypeRes?.postType.validateNull[i].imageUrl ?? "",
  //             placeholderBuilder: (BuildContext context) => const SizedBox(),
  //             width: 20.w,
  //             height: 20.h,
  //           ),

  //           ///
  //           // Image.network(
  //           //   model.visibilityOptions!.options.validateNull[i].icon ?? "",
  //           //   width: 12.w,
  //           //   height: 12.h,
  //           //   errorBuilder: (context, error, stackTrace) => const SizedBox(),
  //           // ),
  //           SizedBox(width: 10.w),
  //           Text(
  //             model.postTypeRes?.postType.validateNull[i].name ?? "",
  //             style: Theme.of(context).textTheme.bodySmall?.copyWith(
  //                   fontSize: 10.sp,
  //                   color: kBlackColor,
  //                   fontWeight: FontWeight.w500,
  //                 ),
  //           ),
  //           Expanded(child: Container()),
  //           (model.postTypeRes?.postType).validateNull[i].isSelect
  //               ? Icon(
  //                   Icons.check,
  //                   color: kCaribbeanCurrentColor,
  //                   size: 14.h,
  //                 )
  //               : Container(),
  //         ],
  //       ),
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
