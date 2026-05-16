import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/figma_dimension.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/profile_info_widget.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/screens/profile_section/profile/profile_view_model.dart';
import 'package:provider/provider.dart';

class BasicInfoSection extends StatelessWidget {
  const BasicInfoSection({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileViewModel>(builder: (context, viewModel, child) {
      return Container(
        width: MediaQuery.of(context).size.width,
        margin: EdgeInsets.fromLTRB(14.w, 0, 14.w, 0),
        padding: EdgeInsets.fromLTRB(21.w, 16.h, 12.w, 12.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(8.r),
            topRight: Radius.circular(8.r),
          ),
          color: kWhiteColor,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            const ProfileHeaderWidget(),
            const Divider(
              height: 0,
              color: kCyanBlueColor,
            ),
            SizedBox(height: 16.h),
            UserInformationWidget(
              work: viewModel.user.works.isNotEmpty
                  ? viewModel.user.works.first
                  : null,
              livesIn: viewModel.user.livesIn,
              isMe: true,
              userProfileId: viewModel.user.id,
              dateOfBirth: viewModel.user.dateOfBirth,
            ),
          ],
        ),
      );
    });
  }
}

///
class ProfileHeaderWidget extends StatelessWidget {
  const ProfileHeaderWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileViewModel>(
      builder: (_, viewModel, child) => Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ///image and settings button row
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              SizedBox(width: 75.w),
              // buildProfileImageContainer(viewModel, context),
              Padding(
                  padding: EdgeInsets.only(top: 4.h),
                  child: NetworkImageWidget(
                    url: viewModel.user.imageUrl.validateNull,
                    height: 85.h,
                    width: 85.w,
                  )
                  // .animate(delay: 100.ms).fadeIn(delay: 100.ms).slide(),
                  ),
              const Spacer(),

              ///setting button
              // buildSettingsButtonContainer(context, viewModel),
              Container(
                width: 80.w,
                height: 40.h,
                decoration: BoxDecoration(
                    color: kCyanBlueColor,
                    borderRadius: BorderRadius.circular(5.r)),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kCyanBlueColor,
                    padding: EdgeInsets.zero,
                    shadowColor: kTransparentColor,
                  ),
                  onPressed: () async {
                    await GoRouter.of(context).push(
                        "${AppRoutes.profilePath}${AppRoutes.settingPath}");
                    if ((viewModel.user.posts ?? []).isNotEmpty) {
                      viewModel.profileRefreshKey.currentState?.show();
                    } else {
                      viewModel.setupUserProfile(isLoad: true);
                    }
                  },
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.settings, size: 12.h, color: kBlackColor),
                        SizedBox(width: 4.5.w),
                        Text("Settings",
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(height: 1)),
                      ]),
                ),
              )
            ],
          ),
          SizedBox(height: 16.h),

          ///name and username
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                  "${"${viewModel.user.firstName}".trim().validateNull} ${"${viewModel.user.lastName}".trim().validateNull}",
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontSize: 14.sp)),
            ],
          ),
          SizedBox(height: 0.h),
          Text(
              ("@${viewModel.user.userName ?? "username"}").trim().validateNull,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: kGreyTextColor, height: 18.0.h.toFigmaHeight(12.h))),
          SizedBox(height: 12.h),

          ///about us
          Padding(
            padding: EdgeInsets.only(left: 12.w, right: 22.w),
            child: Text(
                (viewModel.user.aboutMe ??
                        "Please add your bio, so others can know about you.")
                    .trim()
                    .validateNull,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    letterSpacing: null,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xff0D0F23))),
          ),

          SizedBox(height: 5.h),

          ///edit profile text button
          TextButton(
            style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size(120.w, 35.h),
                maximumSize: Size(120.w, 35.h)),
            onPressed: () => viewModel.routeToEditScreen(),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(kUpdateProfileImage, height: 16.h, width: 16.w),
                  // SizedBox(width: 5.w),
                  Text(
                    "Edit Profile",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          height: 18.0.toFigmaHeight(12),
                          fontWeight: FontWeight.w300,
                          color: kLink2Color.withValues(alpha: .8),
                          decoration: TextDecoration.underline,
                          decorationColor: kLink2Color.withValues(alpha: 0.8),
                        ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 6.h),
        ],
      ),
    );
  }
}
