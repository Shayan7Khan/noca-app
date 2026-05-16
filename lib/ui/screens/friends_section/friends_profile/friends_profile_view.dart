import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/profile_info_widget.dart';
import 'package:noca/ui/screens/friends_section/friends_profile/widgets/header.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/ui/screens/friends_section/friends_profile/widgets/profile_info.dart';
import 'package:noca/ui/screens/friends_section/friends_profile/friends_profile_view_model.dart';

class FriendsProfileView extends StatefulWidget {
  const FriendsProfileView({
    super.key,
    required this.userId,
    this.isRequestReceived = "false",
    this.isRequested = "false",
  });

  final int userId;
  final String isRequested;
  final String isRequestReceived;

  @override
  State<FriendsProfileView> createState() => _FriendsProfileViewState();
}

class _FriendsProfileViewState extends State<FriendsProfileView>
    with TickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) =>
          FriendsProfileViewModel(this, widget.userId, context),
      child: Consumer<FriendsProfileViewModel>(
        builder: (context, viewModel, child) {
          // Show progress indicator when data is loading
          if (viewModel.state == ViewState.busy) {
            return buildProgressIndicator();
          }

          // Handle profile data based on conditions
          if (!viewModel.isDataLoaded) {
            return buildProgressIndicator();
          }

          final profileResponse = viewModel.profileResponse;

          // Show restricted profile if the response is unsuccessful
          if (profileResponse?.success == false) {
            return buildRestrictedProfile();
          }

          // Show profile for friends or non-friends
          final isFriend = profileResponse?.userProfile?.isMyFriend ?? false;
          return isFriend
              ? buildFriendsProfile(viewModel)
              : buildNotFriendProfile(viewModel);
        },
      ),
    );
  }

  Widget buildRestrictedProfile() {
    return Scaffold(
      backgroundColor: kWhiteColor,
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock, size: 80.w),
            SizedBox(height: 20.h),
            Text("Profile is Restricted",
                style: Theme.of(context).textTheme.labelMedium),
            SizedBox(height: 20.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 50.w),
              child: CustomButton(
                text: "Ok",
                onPressed: () => GoRouter.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildFriendsProfile(FriendsProfileViewModel viewModel) {
    return UserProfile(
      viewModel: viewModel,
      isBestFriend:
          viewModel.profileResponse?.userProfile?.isBestFriend ?? false,
    );
  }

  Widget buildProgressIndicator() {
    return const Scaffold(
      backgroundColor: kBackgroundColor,
      body: SpinKitFadingCircle(color: kPrimaryColor, size: 60),
    );
  }

  Widget buildNotFriendProfile(FriendsProfileViewModel viewModel) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: Column(
        children: [
          Container(
            height: 60.h,
            width: MediaQuery.of(context).size.width,
            color: kWhiteColor,
          ),
          ProfileHeader(
            viewModel: viewModel,
            isRequestReceived: viewModel.isRequestReceived ? "true" : "false",
            isRequested: viewModel.isRequested ? "true" : "false",
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 14.w),
            padding: EdgeInsets.fromLTRB(21.w, 0, 14.w, 10.h),
            color: kWhiteColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const Divider(),
                UserInformationWidget(
                  work: viewModel.userData?.works.isNotEmpty ?? false
                      ? viewModel.userData?.works[0]
                      : null,
                  livesIn: viewModel.userData?.livesIn,
                  listOfMutualFriends:
                      viewModel.listOfMutualFriends.validateNull,
                  userProfileId: viewModel.targetUserId,
                  dateOfBirth: viewModel.userData?.dateOfBirth,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
