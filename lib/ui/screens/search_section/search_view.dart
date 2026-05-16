import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/search_section/search_view_model.dart';
import 'package:noca/ui/screens/search_section/widget/all_searched.dart';
import 'package:noca/ui/screens/search_section/widget/people_search.dart';
import 'package:noca/ui/screens/search_section/widget/post_searched.dart';
import 'package:provider/provider.dart';
//T0d0: Fix linter issues (camelCase and spellings)
//T0d0: use class widgets instead of functional widgets

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> with TickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => SearchViewModel(this, context),
      child: Consumer<SearchViewModel>(
        builder: (context, model, child) => CustomProgressIndicator(
          isLoading: model.state == ViewState.busy,
          child: Scaffold(
            backgroundColor: kBackgroundColor,
            body: SafeArea(
              child: Column(
                children: [
                  // buildHeader(),

                  Padding(
                    padding: EdgeInsets.only(right: 20.w),
                    child: Row(
                      children: [
                        Expanded(child: buildSearchFieldWidget(model, context)),
                        IconButton(
                          onPressed: () => GoRouter.of(context).pop(),
                          padding: EdgeInsets.all(2.w),
                          icon: Image(
                            image: const AssetImage(kCrossImage),
                            width: 23.w,
                            height: 23.h,
                            color: kBlackColor,
                          ),
                        )
                      ],
                    ),
                  ),

                  ///
                  !model.dataLoaded
                      ? buildSearchFriendsAnimation()
                      : Expanded(child: SearchResultWidget(viewModel: model))
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Widget buildSearchEventContainer(context) {
  Container buildSearchFieldWidget(
      SearchViewModel model, BuildContext context) {
    return Container(
      padding: EdgeInsets.only(left: 15.w, right: 5.w),
      margin: EdgeInsets.only(left: 25.w, top: 10.h, right: 5.w, bottom: 5.h),
      decoration: BoxDecoration(
        color: const Color(0xffE8EFF1),
        borderRadius: BorderRadius.circular(50.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Image(
              image: const AssetImage(kSearchBlackImage),
              width: 14.w,
              height: 14.h),
          SizedBox(width: 10.w),
          Expanded(
            child: TextFormField(
              textCapitalization: TextCapitalization.words,
              controller: model.textFieldController,
              onFieldSubmitted: (val) => model.performUserSearch(),
              onSaved: (val) => model.performUserSearch(),
              focusNode: model.searchFieldFocusNode,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.only(bottom: 5.h),
                hintText: "Search for a friend or an event",
                hintStyle: inputDecorationTheme(context)
                    .hintStyle
                    ?.copyWith(color: kGreyTextColor),
                border: inputDecorationTheme(context).border,
                focusedBorder: inputDecorationTheme(context).border,
                enabledBorder: inputDecorationTheme(context).border,
              ),
            ),
          ),
          // FilterIconWidget(model: model),
        ],
      ),
    );
  }

  Padding buildHeader() {
    return Padding(
      padding: EdgeInsets.only(left: 24.w, top: 0.h, right: 20.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(kSearchFriendOrEventText,
              style: headingTextStyle.copyWith(color: kSquidInkColor)),
          IconButton(
              onPressed: () => GoRouter.of(context).pop(),
              padding: EdgeInsets.all(2.h),
              icon: Image(
                image: const AssetImage(kCrossImage),
                width: 23.w,
                height: 23.h,
                color: kBlackColor,
              ))
        ],
      ),
    );
  }

  Widget buildSearchFriendsAnimation() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Lottie.asset(
          kLottieSearch,
          width: 200.w,
          height: 200.h,
        ),
        Text(
          "Search Friends",
          style: bodyTextStyle.copyWith(color: kBlackColor),
        ),
      ],
    );
  }

  InputDecorationTheme inputDecorationTheme(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.copyWith(border: InputBorder.none);
}

class SearchResultWidget extends StatelessWidget {
  const SearchResultWidget({super.key, required this.viewModel});
  final SearchViewModel viewModel;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        buildTabBar(context),
        buildTabView(viewModel, context),
      ],
    );
  }

  Widget buildTabView(SearchViewModel viewModel, BuildContext context) {
    // Handle the busy state early
    if (viewModel.state == ViewState.busy) {
      return const SizedBox(); // Return a blank widget when in busy state
    }

    return DefaultTabController(
      animationDuration: const Duration(milliseconds: 1000),
      initialIndex: viewModel.currentTabIndex,
      length: 4,
      child: Expanded(
        child: TabBarView(
          controller: viewModel.tabController,
          children: [
            // Tab 1: All Search
            _buildTabContent(
              viewModel.isPostSearchEmpty() &&
                  viewModel.isUserSearchEmpty() &&
                  viewModel.isEventSearchEmpty() &&
                  viewModel.isCurrentTabIndexZero(),
              viewModel,
              AllSearchWidget(viewModel: viewModel),
            ),

            // Tab 2: People Search
            _buildTabContent(
              viewModel.isUserSearchEmpty() && viewModel.isCurrentTabIndexOne(),
              viewModel,
              PeopleSearchWidget(viewModel: viewModel),
            ),

            // Tab 3: Post Search
            _buildTabContent(
              viewModel.isPostSearchEmpty() && viewModel.isCurrentTabIndexTwo(),
              viewModel,
              PostSearchWidget(viewModel: viewModel),
            ),

            // Tab 4: Post Search
            _buildTabContent(
              viewModel.isEventSearchEmpty() &&
                  viewModel.isCurrentTabIndexThree(),
              viewModel,
              EventSearchWidgt(viewModel: viewModel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent(
      bool shouldShowEmptyResult, SearchViewModel viewModel, Widget widget) {
    return shouldShowEmptyResult
        ? buildEmptyResultWidget(viewModel.context)
        : widget;
  }

  TabBar buildTabBar(BuildContext context) {
    return TabBar(
      controller: viewModel.tabController,
      indicatorColor: kPrimaryColor,
      indicatorPadding: EdgeInsets.symmetric(horizontal: 30.h),
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: kTransparentColor,
      tabs: [
        Tab(icon: buildTabTextWidget(context, "All")),
        Tab(icon: buildTabTextWidget(context, "People")),
        Tab(icon: buildTabTextWidget(context, "Posts")),
        Tab(icon: buildTabTextWidget(context, "Events")),
      ],
    );
  }

  Text buildTabTextWidget(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context)
          .textTheme
          .bodyMedium
          ?.copyWith(fontWeight: FontWeight.w500),
    );
  }

  Widget buildEmptyResultWidget(context) {
    return Padding(
      padding: EdgeInsets.only(top: 80.h),
      child: Column(
        children: [
          Image.asset(kEmptyImage, width: 215.w, height: 160.h),
          SizedBox(height: 25.h),
          Text(
            "No result found",
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          Text(
            "Try shortening or rephrasing your search.",
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

//+13698963698 sami khan
///+136.8238468 sami jan
