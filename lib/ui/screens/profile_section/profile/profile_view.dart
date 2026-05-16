import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/repo/profile_repository/profile_repository.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/other/clear_cache_button.dart';
import 'package:noca/ui/custom_widgets/other/section_no_internet_widget.dart';
import 'package:noca/ui/custom_widgets/other/top_status_widget.dart';
import 'package:noca/ui/custom_widgets/shimmers/profile_shimmer.dart';
import 'package:noca/ui/screens/profile_section/profile/profile_view_model.dart';
import 'package:noca/ui/screens/profile_section/profile/widgets/info_section.dart';
import 'package:noca/ui/screens/profile_section/profile/widgets/notification_tile.dart';
import 'package:noca/ui/screens/profile_section/profile/widgets/tab_bar.dart';
import 'package:noca/ui/screens/profile_section/profile/widgets/tab_view.dart';
import 'package:provider/provider.dart';

/// Profile View Screen
class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProfileViewModel(this, context),
      child: const _ProfileViewBody(),
    );
  }
}

/// Main Body Widget (Stateful for TickerProviderStateMixin)
class _ProfileViewBody extends StatefulWidget {
  const _ProfileViewBody();

  @override
  State<_ProfileViewBody> createState() => _ProfileViewBodyState();
}

class _ProfileViewBodyState extends State<_ProfileViewBody>
    with TickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: kBackgroundColor,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            toolbarHeight: 20.h,
            shadowColor: kTransparentColor,
            backgroundColor: Colors.white,
            surfaceTintColor: kTransparentColor,
          ),
          body: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    TopStatusWidget(status: viewModel.topStatus),
                    Expanded(child: _buildBody(context, viewModel)),
                  ],
                ),
                // Clear Cache Button (debug only)
                Positioned(
                  bottom: 16,
                  left: 16,
                  child: ClearCacheButton(
                    onClear: () async {
                      final profileRepo = locator<ProfileRepository>();
                      await profileRepo.clearCache();
                      viewModel.clearLocalData();
                      viewModel.initUser();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Builds body based on state
  Widget _buildBody(BuildContext context, ProfileViewModel viewModel) {
    if (!viewModel.isProfileLoaded && !viewModel.hasDataFromCache) {
      return const ProfileShimmer();
    }

    // Show "No Internet" widget when offline AND no cache
    if (viewModel.hasNoDataToShow) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: const Center(
              child: SectionNoInternetWidget(sectionName: "profile"),
            ),
          ),
        ],
      );
    }

    // Show profile content
    return _buildProfileContent(context, viewModel);
  }

  /// Builds Profile Content
  Widget _buildProfileContent(
      BuildContext context, ProfileViewModel viewModel) {
    return NestedScrollView(
      controller: viewModel.scrollController,
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        SliverToBoxAdapter(
            child: Column(
          children: [
            if (viewModel.isProfileLoaded) _buildProfileDetails(viewModel),
          ],
        )),
        SliverPersistentHeader(
          pinned: true,
          floating: true,
          delegate: TabBarDelegate(
            child: const ProfileTabBarWidget(),
          ),
        ),
      ],
      body: ProfileTabViewWidget(),
    );
  }

  Widget _buildProfileDetails(ProfileViewModel viewModel) {
    return Column(
      children: [
        const BasicInfoSection(),
        NotificationTileWidget(viewModel: viewModel),
      ],
    );
  }
}

class TabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  TabBarDelegate({required this.child});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 15.w),
      color: kWhiteColor,
      child: child,
    );
  }

  @override
  double get maxExtent => kToolbarHeight;

  @override
  double get minExtent => kToolbarHeight;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}
