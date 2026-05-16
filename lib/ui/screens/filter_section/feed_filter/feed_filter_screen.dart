import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button_with_icon.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';
import 'package:noca/ui/screens/feed_section/feed/feed_view_model.dart';
import 'package:noca/ui/screens/filter_section/feed_filter/widgets/post_type_fl.dart';
import 'package:noca/ui/screens/filter_section/feed_filter/widgets/relation_type_filters.dart';
import 'package:noca/ui/screens/filter_section/feed_filter/widgets/sort_distance.dart';

class FeedFilterScreen extends StatefulWidget {
  const FeedFilterScreen({super.key, required this.feedViewModel});
  final FeedViewModel feedViewModel;
  @override
  State<FeedFilterScreen> createState() => _FeedFilterScreenState();
}

class _FeedFilterScreenState extends State<FeedFilterScreen>
    with SingleTickerProviderStateMixin {
  late TabController feedFilterTabController;
  @override
  void initState() {
    feedFilterTabController = TabController(length: 2, vsync: this);
    feedFilterTabController.addListener(() {
      widget.feedViewModel.log
          .w("feedFilterTabController==>${feedFilterTabController.index}");
      widget.feedViewModel.selectedFilterIndex = feedFilterTabController.index;
      widget.feedViewModel.log
          .w("selectedFilterIndex $widget.feedViewModel.selectedFilterIndex");
      if (mounted) setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.feedViewModel;
    return DefaultTabController(
      length: 2,
      child: SingleChildScrollView(
        child: Container(
            width: 1.sw,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
            ),
            child: Stack(children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    18.0.heightSizeBox,
                    Container(
                      height: 5.h,
                      width: 74.w,
                      decoration: const BoxDecoration(color: kGainsColor),
                    ),
                    13.0.heightSizeBox,

                    ///
                    _buildFilterHeader(model),

                    SizedBox(height: 16.h),

                    /// Tabs
                    _buildTabBar(),

                    /// Tab Content
                    SizedBox(
                      width: MediaQuery.of(context).size.width,
                      height: model.selectedFilterIndex == 0 ? 380.h : 180,
                      child: TabBarView(
                        controller: feedFilterTabController,
                        children: [
                          _buildFiltersWidget(model),
                          _buildSortingWidget(model),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildActionButtons(context, model),
              ),
            ])),
      ),
    );
  }

  Widget _buildFilterHeader(FeedViewModel model) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Filter & Sorting",
          style: bodyTextStyle.copyWith(
            color: kNileBlueColor,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        InkWell(
          onTap: () {
            model.selectedFilterIndex = 0;
            GoRouter.of(context).pop();
          },
          child: Icon(Icons.close, color: kNileBlueColor, size: 24.w),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Flexible(
      flex: 1,
      fit: FlexFit.loose,
      child: Container(
        color: kCyanBlue,
        child: TabBar(
          controller: feedFilterTabController,
          labelColor: kPrimaryColor,
          unselectedLabelColor: kNileBlueColor,
          indicatorColor: kPrimaryColor,
          // indicatorWeight: 3.h,
          dividerColor: kTransparentColor,
          indicatorSize: TabBarIndicatorSize.tab,
          onTap: (val) {
            widget.feedViewModel.selectedFilterIndex = val;
            setState(() {});
          },
          tabs: [
            Tab(
                child: Text("Filter",
                    style: TextStyle(
                        fontSize: 14.sp, fontWeight: FontWeight.bold))),
            Tab(
                child: Text("Sorting",
                    style: TextStyle(
                        fontSize: 14.sp, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltersWidget(FeedViewModel model) {
    // Only set "Global View" if the radius controller is empty and no radius filtering is desired
    // if (model.radiusController.text.isEmpty && model.selectedRadius.isEmpty) {
    //   model.radiusController.text = "Global View";
    // }
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (model.postTypeOptions.isNotEmpty)
            SizedBox(child: FilterByPostType(feedViewModel: model)),
          FilterByRelation(feedViewModel: model),
          12.verticalSpace,
          FilterTitle(
              titleText:
                  "View posts & events within (${model.authService.distanceUnit?.shortUnit ?? "km"})"),
          8.verticalSpace,
          InputTextFormField(
            hintText: "10 radius",
            controller: model.radiusController,
            obscureText: false,
            validator: (val) => null,
            inputFormatters: [
              //only numbers
              FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
            ],
            // onChanged: (val) => widget.viewModel.updateRadius(val),
          ),
        ],
      ),
    );
  }

  Widget _buildSortingWidget(FeedViewModel model) {
    return SortingOptionsWidget(feedViewModel: model);
  }

  Widget _buildActionButtons(BuildContext context, FeedViewModel model) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: kWhiteColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            spreadRadius: 0,
            blurRadius: 20,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          CustomElevatedButton(
            backgroundColor: const Color(0xffE5E7EB),
            icon: kCrossImage,
            iconColor: const Color(0xff42526E),
            fontColor: const Color(0xff374151),
            height: 48.h,
            width: MediaQuery.of(context).devicePixelRatio > 2 ? 158.w : 140.w,
            title: "Reset",
            includeIcon: false,
            fontSize: 14.sp,
            iconHeight: 14.h,
            iconWidth: 14.w,
            radius: 8.r,
            fontWeight: FontWeight.bold,
            onTap: () {
              model.filterReset();
              GoRouter.of(context).pop();
            },
          ),
          CustomElevatedButton(
            backgroundColor: kPrimaryColor,
            icon: kTikImage,
            iconColor: kWhiteColor,
            fontColor: kWhiteColor,
            height: 48.h,
            width: MediaQuery.of(context).devicePixelRatio > 2 ? 158.w : 140.w,
            title: 'Apply',
            radius: 8.r,
            fontSize: 14.sp,
            iconHeight: 14.h,
            iconWidth: 14.w,
            includeIcon: false,
            fontWeight: FontWeight.bold,
            onTap: () {
              // Future.delayed(const Duration(milliseconds: 200), () {
              GoRouter.of(context).pop();
              // });
              model.postLoadingIndex = 0;
              model.getPosts(isLoad: true);
              model.selectedFilterIndex = 0;
            },
          ),
        ],
      ),
    );
  }

  Widget buildDivider() => const Divider(
        height: 0,
        color: kCyanBlueColor,
      );
}
