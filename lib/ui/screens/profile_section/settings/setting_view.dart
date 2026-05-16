import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/extensions/bool.extension.core.dart';
import 'package:noca/ui/custom_widgets/dialogs/auth_dialog.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/profile_section/settings/setting_view_model.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => SettingsVieModel(context),
      child: Consumer<SettingsVieModel>(
        builder: (context, model, child) => CustomProgressIndicator(
          isLoading: model.state == ViewState.busy,
          child: Scaffold(
            backgroundColor: kBackgroundColor,
            body: SingleChildScrollView(
              child: Column(
                children: [
                  // const CustomSearchBar(),
                  Container(
                      height: 60.h,
                      width: MediaQuery.of(context).size.width,
                      color: kWhiteColor),
                  Container(
                    decoration: BoxDecoration(
                        color: kWhiteColor,
                        borderRadius: BorderRadius.circular(8.r)),
                    margin: EdgeInsets.all(14.h),
                    padding:
                        EdgeInsets.only(left: 23.w, top: 21.h, bottom: 20.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildHeader(context),
                        SizedBox(height: 21.h),
                        buildHeadingTextWidget("Account settings", context),
                        buildProfileSettingsTile(context),
                        buildDivider(),
                        buildChangePasswordTile(model, context),
                        buildDivider(),
                        buildArchivedPostsTile(model, context),
                        buildDivider(),
                        SizedBox(height: 20.h),
                        buildHeadingTextWidget(
                            "Notifications setting", context),
                        buildPushNotificationsTile(model),
                        buildDivider(),
                        SizedBox(height: 20.h),
                        buildHeadingTextWidget("General", context),
                        buildSendFeedbackTile(context),
                        buildDivider(),
                        buildPrivacyPolicyTile(context, model),
                        buildDivider(),
                        buildLogoutCard(context, model),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildHeader(context) {
    return Row(
      children: [
        IconButton(
            padding: EdgeInsets.only(right: 14.w),
            onPressed: () => GoRouter.of(context).pop(),
            icon: const Icon(Icons.arrow_back_ios, size: 16)),
        Text("Settings", style: Theme.of(context).textTheme.displayLarge),
      ],
    );
  }

  buildLogoutCard(BuildContext context, SettingsVieModel model) {
    return SettingTile(
      backgroundColor: kTransparentColor,
      title: "Logout",
      subTitle: "",
      imageUrl: klogoutButton,
      iconHeight: 18.h,
      iconWidth: 18.w,
      onTap: () {
        model.logout();
      },
    );
  }

  Widget buildHeadingTextWidget(String text, BuildContext context) {
    return Text(text.toUpperCase(),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: kSlateGreyColor.withValues(alpha: 0.7),
            fontWeight: FontWeight.w600));
  }

  Widget buildProfileSettingsTile(BuildContext context) {
    return SettingTile(
      backgroundColor: kAzureColor.withValues(alpha: 0.2),
      title: "Profile Settings",
      subTitle: "Profile visibility, Settings",
      imageUrl: kProImage,
      onTap: () {
        GoRouter.of(context)
            .push("${AppRoutes.profilePath}${AppRoutes.profileSettingPath}");
      },
    );
  }

  Widget buildChangePasswordTile(SettingsVieModel model, BuildContext context) {
    return SettingTile(
      backgroundColor: kRoyalBlueColor.withValues(alpha: 0.2),
      title: "Change Password",
      subTitle: "Change your current password.",
      imageUrl: kLockImage,
      onTap: () {
        if (model.authService.userProfile?.isSocialAuth.isTrue == false) {
          GoRouter.of(context)
              .push("${AppRoutes.profilePath}${AppRoutes.changePassPath}");
        } else {
          showDialog(
            builder: (BuildContext context) => AuthDialog(
              title: "Password",
              message:
                  "You don't have password,\nYou are logged in via social account",
              onTap: () {},
            ),
            context: context,
          );
        }
      },
    );
  }

  Widget buildArchivedPostsTile(SettingsVieModel model, BuildContext context) {
    return SettingTile(
      backgroundColor: kRoyalBlueColor.withValues(alpha: 0.2),
      title: "Archived Posts",
      subTitle: "Manage your hidden posts",
      imageUrl: kArchivedIcon,
      iconWidth: 16,
      iconHeight: 16,
      onTap: () {
        GoRouter.of(context)
            .push("${AppRoutes.profilePath}${AppRoutes.archivePostPath}");
      },
    );
  }

  Widget buildPushNotificationsTile(SettingsVieModel model) {
    return SettingTile(
      backgroundColor: kTurquoiseColor.withValues(alpha: 0.2),
      title: "Push Notifications",
      subTitle: "Allow notifications from Noca",
      imageUrl: kNotifyImage,
      isIncludeSwitch: true,
      isLoading: model.isLoading,
      model: model,
      onTap: () {},
    );
  }

  Widget buildSendFeedbackTile(BuildContext context) {
    return SettingTile(
      backgroundColor: kTurquoiseColor.withValues(alpha: 0.2),
      title: "Send Feedback",
      subTitle: "Share your thought",
      imageUrl: kMailImage,
      onTap: () {
        GoRouter.of(context)
            .push("${AppRoutes.profilePath}${AppRoutes.feedbackPath}");
      },
    );
  }

  Widget buildPrivacyPolicyTile(
      BuildContext context, SettingsVieModel viewModel) {
    return SettingTile(
      onTap: () {
        viewModel.launchURL("https://testnoca.antonx.co.uk/privacy");
      },
      backgroundColor: kSquidInkColor.withValues(alpha: 0.2),
      imageUrl: kEyeHideImage,
      title: "Privacy Policy",
      subTitle: "Read how we protect your data",
    );
  }

  Widget buildRateOurAppTile() {
    return SettingTile(
      backgroundColor: kBittersweetColor.withValues(alpha: 0.2),
      imageUrl: kLoveImage,
      subTitle: "Rate & Review us",
      title: "Rate Our App",
    );
  }

  Divider buildDivider() => const Divider(
        height: 0,
        color: kCyanBlueColor,
      );
}

class SettingTile extends StatelessWidget {
  const SettingTile(
      {super.key,
      required this.backgroundColor,
      required this.title,
      required this.subTitle,
      required this.imageUrl,
      this.isIncludeSwitch = false,
      this.isLoading = false,
      this.onTap,
      this.model,
      this.iconHeight,
      this.iconWidth});
  final Color backgroundColor;
  final String title, subTitle, imageUrl;
  final VoidCallback? onTap;
  final bool isIncludeSwitch;
  final bool isLoading;
  final SettingsVieModel? model;
  final double? iconWidth;
  final double? iconHeight;
  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      tileColor: kWhiteColor,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      title: Text(title,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: subTitle.isNotEmpty
          ? Text(
              subTitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: kSlateGrayColor,
                  ),
            )
          : null,
      leading: CircleAvatar(
          backgroundColor: backgroundColor,
          radius: 16.r,
          child: Image.asset(
            imageUrl,
            width: iconWidth,
            height: iconHeight,
          )),
      trailing: isIncludeSwitch
          ? SizedBox(
              width: 41.w,
              height: 23.h,
              child: isLoading
                  ? const SpinKitFadingCircle(color: kPrimaryColor, size: 40)
                  : FlutterSwitch(
                      activeColor: kCoralColor,
                      inactiveColor: kPlatinumColor,
                      value: model!.notificationSwitch,
                      toggleSize: 17.h,
                      onToggle: (val) {
                        model?.toggleSwitch(val);
                      },
                    ),
            )
          : null,
    );
  }
}
