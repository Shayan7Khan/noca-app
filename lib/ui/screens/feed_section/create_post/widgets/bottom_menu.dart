import 'package:cached_network_svg_image/cached_network_svg_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/ui/custom_widgets/other/triangle_shape.dart';
import 'package:noca/ui/screens/feed_section/create_post/create_post_vm.dart';
import 'package:noca/ui/screens/feed_section/create_post/widgets/bottom_menu_widget.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/extensions/list.extension.core.dart';

class PostOptions extends StatelessWidget {
  const PostOptions({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CreatePostViewModel>(
      builder: (context, model, child) {
        final bottomMenus = [
          model.isPostTypeLoaded
              ? _buildPostTypeDropDown2(model)
              : SizedBox(
                  width: 30.w,
                  height: 30.h,
                  child: SpinKitFadingCircle(
                    color: kPrimaryColor,
                    size: 20.sp,
                  ),
                ),
          const Divider(height: 0),
          GestureDetector(
            onTap: () {
              model.getLocationAddress(context);
            },
            child: PostBottomMenu(
              title: 'Location',
              imageUrl: kLocationImage,
              isIncludeIcon: false,
              subtitle: model.pinLocation.address.validateNull.trim(),
              model: model,
            ),
          ),
          const Divider(height: 0),
          model.isMoreOptionExplored
              ? PostBottomMenu(
                  title: 'Set Expiration',
                  imageUrl: kCalenderImage,
                  isIncludeIcon: false,
                  subtitle: kTimeText,
                  model: model)
              : InkWell(
                  onTap: () {
                    model.toggleMoreOption();
                  },
                  child: PostBottomMenu(
                      title: 'More',
                      imageUrl: kMoreImage,
                      isIncludeIcon: false,
                      subtitle: ' ',
                      model: model)),
        ];

        return Container(
          width: 375.w,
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

  Widget _buildPostTypeDropDown2(CreatePostViewModel model) {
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
      child: PostBottomMenu(
        title: 'Post Type',
        imageUrl: kPostImage,
        isIncludeIcon: true,
        subtitle: model.postTypeName,
        model: model,
      ),
    );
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

  Widget _buildDivider() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10.h),
      height: 5.h,
      width: 40.w,
      decoration: const BoxDecoration(color: kPlatinumColor),
    );
  }
}
