import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/profile_section/profile_setting/profile_setting_view_model.dart';
import 'package:provider/provider.dart';

class ProfileSettingView extends StatelessWidget {
  const ProfileSettingView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => ProfileSettingViewModel(context),
      child: Consumer<ProfileSettingViewModel>(
        builder: (context, model, child) => CustomProgressIndicator(
          isLoading: model.state == ViewState.busy,
          child: Scaffold(
            backgroundColor: kBackgroundColor,
            body: SingleChildScrollView(
              child: Column(
                children: [
                  ///
                  // const CustomSearchBar(),
                  Container(
                    height: 103.h,
                    width: MediaQuery.of(context).size.width,
                    color: kWhiteColor,
                    child: Padding(
                      padding: EdgeInsets.only(top: 60.h, left: 16.w),
                      child: buildHeader(context),
                    ),
                  ),

                  ///
                  buildBody(context, model),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  buildBody(context, ProfileSettingViewModel model) {
    return StatefulBuilder(
      builder: (BuildContext context, void Function(void Function()) setState) {
        return Container(
          decoration: BoxDecoration(
              color: kWhiteColor, borderRadius: BorderRadius.circular(8.r)),
          margin: EdgeInsets.all(14.h),
          padding: EdgeInsets.only(left: 23.w, top: 21.h, bottom: 15.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 21.0.heightSizeBox,

              ///privacy
              ///
              buildTItleWidget(context, "PRIVACY"),
              SettingTileWidget(
                backgroundColor: kTurquoiseColor.withValues(alpha: 0.2),
                title: "My geographic location",
                subTitle: "Your location can be seen",
                imageUrl: kWorldImage,
                isIncludeSwitch: false,
                settingValue: model.locationStatusSwitch,
                loading: model.isLocationLoading,
                model: model,
                onSwitchToggle: (val) {},
              ),
              SettingTileWidget(
                  backgroundColor: kSquidInkColor.withValues(alpha: 0.2),
                  title: "Friends",
                  subTitle: "",
                  imageUrl: kEyeHideImage,
                  isIncludeSwitch: model.state == ViewState.busy ? false : true,
                  isDense: true,
                  settingValue: model.geographicPrivacy.friend ?? false,
                  loading: model.isProfileVisibilityLoaded,
                  model: model,
                  onSwitchToggle: (newValue) {
                    setState(() {
                      model.geographicPrivacy.friend = newValue;
                      model.updateLocationStatus();
                    });
                  }),
              SettingTileWidget(
                  backgroundColor: kSquidInkColor.withValues(alpha: 0.2),
                  title: "Friends of Friends",
                  subTitle: "",
                  imageUrl: kEyeHideImage,
                  isIncludeSwitch: model.state == ViewState.busy ? false : true,
                  isDense: true,
                  settingValue: model.geographicPrivacy.friendOfFriend ?? false,
                  loading: model.isProfileVisibilityLoaded,
                  model: model,
                  onSwitchToggle: (newValue) {
                    setState(() {
                      model.geographicPrivacy.friendOfFriend = newValue;
                      model.updateLocationStatus();
                    });
                  }),

              buildDivider(),
              //distance unit
              SettingTileWidget(
                backgroundColor: kAntiFlashWhite.withValues(alpha: 0.2),
                title: "Distance Unit",
                subTitle: "Switch between miles and kilometers",
                imageUrl: klocImage,
                isIncludeSwitch: false,
                model: model,
                onSwitchToggle: (val) {},
              ),
              ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: model.unitsList.length,
                itemBuilder: (context, index) {
                  final unit = model.unitsList[index]['unit'] ?? "miles";
                  return SettingTileWidget(
                    backgroundColor: kSquidInkColor.withValues(alpha: 0.2),
                    title: unit[0].toUpperCase() + unit.substring(1),
                    selectedValue: unit,
                    isRadionButton: true,
                    subTitle: "",
                    imageUrl: kEyeHideImage,
                    isIncludeSwitch: true,
                    isDense: true,
                    selectedUnit: model.selectedUnit.unit,
                    model: model,
                    onChanged: (newValue) {
                      setState(() {
                        model.selectedUnit.unit = newValue;
                        model.updateDistanceUnit();
                      });
                    },
                    onSwitchToggle: (newValue) {},
                  );
                },
                separatorBuilder: (context, index) => 2.verticalSpace,
              ),

              ///profile visibility
              SettingTileWidget(
                backgroundColor: kSquidInkColor.withValues(alpha: 0.2),
                title: "Profile visibility",
                subTitle: "Set your profile visibility for each group",
                imageUrl: kEyeHideImage,
                isIncludeSwitch: false,
                includePopUp: false,
                model: model,
                onSwitchToggle: (val) {},
              ),
              SettingTileWidget(
                  backgroundColor: kSquidInkColor.withValues(alpha: 0.2),
                  title: "Friends",
                  subTitle: "",
                  imageUrl: kEyeHideImage,
                  isIncludeSwitch: model.state == ViewState.busy ? false : true,
                  isDense: true,
                  settingValue: model.profileVisibility.friend ?? false,
                  loading: model.isProfileVisibilityLoaded,
                  model: model,
                  onSwitchToggle: (newValue) {
                    setState(() {
                      model.profileVisibility.friend = newValue;
                      model.updateProfileVisibility();
                    });
                  }),
              SettingTileWidget(
                  backgroundColor: kSquidInkColor.withValues(alpha: 0.2),
                  title: "Friends of Friends",
                  subTitle: "",
                  imageUrl: kEyeHideImage,
                  isIncludeSwitch: model.state == ViewState.busy ? false : true,
                  settingValue: model.profileVisibility.friendOfFriend ?? false,
                  loading: model.isProfileVisibilityLoaded,
                  isDense: true,
                  model: model,
                  onSwitchToggle: (newValue) {
                    setState(() {
                      model.profileVisibility.friendOfFriend = newValue;
                      model.updateProfileVisibility();
                    });
                  }),
              SettingTileWidget(
                  backgroundColor: kSquidInkColor.withValues(alpha: 0.2),
                  title: "Public",
                  subTitle: "",
                  imageUrl: kEyeHideImage,
                  isIncludeSwitch: model.state == ViewState.busy ? false : true,
                  isDense: true,
                  settingValue: model.profileVisibility.public ?? false,
                  loading: model.isProfileVisibilityLoaded,
                  model: model,
                  onSwitchToggle: (newValue) {
                    setState(() {
                      model.profileVisibility.public = newValue;
                    });
                    model.updateProfileVisibility();
                  }),

              buildDivider(),

              ///messages
              SettingTileWidget(
                backgroundColor: kCoralColor.withValues(alpha: 0.2),
                title: "Receive Messages from",
                subTitle: "Set your availability for each group",
                imageUrl: kMailImage,
                isIncludeSwitch: false,
                isIncludeIcon: false,
                model: model,
                onSwitchToggle: (val) {},
              ),
              SettingTileWidget(
                backgroundColor: kSquidInkColor.withValues(alpha: 0.2),
                title: "Friends",
                subTitle: "",
                imageUrl: kEyeHideImage,
                isIncludeSwitch: model.state == ViewState.busy ? false : true,
                isDense: true,
                settingValue: model.messagePrivacy.friend ?? false,
                loading: model.isProfileVisibilityLoaded,
                model: model,
                onSwitchToggle: (newValue) {
                  setState(() {
                    model.messagePrivacy.friend = newValue;
                  });
                  model.updateMessagePrivacy();
                },
              ),
              SettingTileWidget(
                backgroundColor: kSquidInkColor.withValues(alpha: 0.2),
                title: "Friends of Friends",
                subTitle: "",
                imageUrl: kEyeHideImage,
                isIncludeSwitch: model.state == ViewState.busy ? false : true,
                settingValue: model.messagePrivacy.friendOfFriend ?? false,
                loading: model.isProfileVisibilityLoaded,
                isDense: true,
                model: model,
                onSwitchToggle: (newValue) {
                  setState(() {
                    model.messagePrivacy.friendOfFriend = newValue;
                    model.updateMessagePrivacy();
                  });
                },
              ),

              buildDivider(),

              ///delete
              SettingTileWidget(
                title: "Delete Account",
                subTitle: "Your account will delete permanently",
                imageUrl: kEyeHideImage,
                isDeleteButton: true,
                model: model,
                onSwitchToggle: (val) {},
                onTap: () => model.accountDeleteConfirmation(),
                backgroundColor: kSquidInkColor.withValues(alpha: 0.2),
              )
            ],
          ),
        );
      },
    );
  }

  Widget buildDivider() => const Divider(
        height: 0,
        color: kCyanBlueColor,
      );

  Widget buildTItleWidget(context, String title) {
    return Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: kSlateGreyColor.withValues(alpha: 0.7),
            fontSize: 12.sp,
            height: 1.5,
          ),
    );
  }

  Row buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          padding: EdgeInsets.only(right: 14.w),
          onPressed: () => GoRouter.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios, size: 16),
        ),
        Text(
          "Profile Settings",
          style: Theme.of(context).textTheme.displayLarge,
        ),
      ],
    );
  }
}

class SettingTileWidget extends StatelessWidget {
  const SettingTileWidget(
      {super.key,
      required this.backgroundColor,
      required this.title,
      required this.subTitle,
      required this.imageUrl,
      required this.onSwitchToggle,
      this.selectedValue,
      this.isRadionButton = false,
      this.includePopUp = false,
      this.isDeleteButton = false,
      this.isIncludeSwitch = false,
      this.loading = false,
      this.settingValue = false,
      this.isIncludeIcon = false,
      this.isDense = false,
      this.onTap,
      this.onChanged,
      this.selectedUnit,
      required this.model});
  final Color backgroundColor;
  final String title;
  final String? selectedValue;
  final String? selectedUnit;

  final String subTitle;
  final String imageUrl;
  final void Function(bool) onSwitchToggle;
  final void Function()? onTap;
  final void Function(dynamic)? onChanged;
  final bool loading;
  final bool isRadionButton;
  final bool isDeleteButton;
  final bool settingValue;
  final bool includePopUp;
  final bool isIncludeSwitch;
  final bool isIncludeIcon;
  final ProfileSettingViewModel model;
  final bool isDense;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ListTile(
          contentPadding: EdgeInsets.zero,
          visualDensity: isDense
              ? const VisualDensity(vertical: -4)
              : const VisualDensity(vertical: 0, horizontal: 0),
          title: buildTitleWidget(context),
          subtitle: subTitle.isEmpty ? null : buildSubTItleWidget(context),
          leading:
              subTitle.isEmpty ? SizedBox(width: 40.w) : buildLeadingWidget(),
          trailing: buildTrailingWidget()),
    );
  }

  Text buildTitleWidget(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context)
          .textTheme
          .bodyMedium
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }

  Text buildSubTItleWidget(BuildContext context) {
    return Text(
      subTitle,
      style: Theme.of(context)
          .textTheme
          .bodySmall
          ?.copyWith(color: kCadetGreyColor),
    );
  }

  Container buildLeadingWidget() {
    return Container(
      height: 32.h,
      width: 32.w,
      decoration:
          ShapeDecoration(color: backgroundColor, shape: const CircleBorder()),
      child: isDeleteButton
          ? Icon(Icons.delete_forever_sharp, size: 25.h)
          : Image.asset(imageUrl, height: 10.h, width: 10.w),
    );
  }

  buildTrailingWidget() {
    return isRadionButton
        ? buildRadioButtons()
        : isIncludeSwitch
            ? buildSwitchWidget()
            : includePopUp
                ? languagePopUp(model)
                : isDeleteButton
                    ? emptyWidget()
                    : isIncludeIcon
                        ? forwardArrowWidget()
                        : emptyWidget();
  }

  Padding forwardArrowWidget() {
    return Padding(
      padding: EdgeInsets.only(right: 30.w),
      child: const Icon(
        Icons.keyboard_arrow_right_outlined,
        size: 35,
        color: kBrightGrayColor,
      ),
    );
  }

  Container emptyWidget() => Container(width: 1.w);

  Container buildSwitchWidget() {
    return Container(
      margin: EdgeInsets.only(right: 24.w),
      width: 41.w,
      height: 23.h,
      child: FlutterSwitch(
          activeColor: kCoralColor,
          inactiveColor: kPlatinumColor,
          value: settingValue,
          toggleSize: 17.h,
          onToggle: onSwitchToggle),
    );
  }

  Container buildRadioButtons() {
    return Container(
        margin: EdgeInsets.only(right: 24.w),
        width: 41.w,
        height: 23.h,
        child: Radio(
          activeColor: kPrimaryColor,
          value: selectedValue,
          groupValue: selectedUnit,
          onChanged: onChanged,
        )
        //
        );
  }

  PopupMenuButton languagePopUp(ProfileSettingViewModel model) {
    return PopupMenuButton(
      splashRadius: 90,
      color: kWhiteColor,
      position: PopupMenuPosition.under,
      onSelected: (val) {
        model.toggleLanguage(int.parse(val.toString()));
      },
      constraints: BoxConstraints(maxWidth: 300.w),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10.r))),
      itemBuilder: (context) => <PopupMenuEntry>[
        PopupMenuItem(
          padding: EdgeInsets.zero,
          child: Container(
            height: 50.h,
            width: 300.w,
            padding: EdgeInsets.zero,
            margin: EdgeInsets.zero,
            decoration: BoxDecoration(
              color: kGreyTextColor,
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(5.r),
                  topRight: Radius.circular(5.r)),
            ),
            child: Center(
              child: Text(
                'Select a Language',
                style: bodyTextStyle1.copyWith(fontSize: 12.sp),
              ),
            ),
          ),
        ),
        for (var index = 0; index < 3; index++) _myRadioTile(index, model),
      ],
      initialValue: model.selectedLanguageIndex,
      iconSize: 90.h,
      offset: const Offset(0, 15),
      child: Padding(
        padding: EdgeInsets.only(right: 30.w),
        child: const Icon(
          Icons.keyboard_arrow_down_outlined,
          size: 35,
          color: kBrightGrayColor,
        ),
      ),
    );
  }

  PopupMenuItem<dynamic> _myRadioTile(
      int index, ProfileSettingViewModel model) {
    return PopupMenuItem(
      value: index,
      enabled: true,
      padding: EdgeInsets.zero,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        height: 47.h,
        width: 300.w,
        color: kWhiteColor,
        child: Row(
          children: [
            Radio(
              value: model.selectedLanguageIndex == index ? true : false,
              groupValue: true,
              onChanged: (val) {
                model.toggleLanguage(index);
              },
              activeColor: model.selectedLanguageIndex == index
                  ? kCoralColor
                  : kBlackColor,
            ),
            10.0.widthSizeBox,
            Text(
              "English",
              style: bodyTextStyle1.copyWith(
                color: model.selectedLanguageIndex == index
                    ? kCoralColor
                    : kBlackColor,
                fontSize: 10.sp,
                letterSpacing: -0.2,
                height: 2.h,
              ),
            ),
            Expanded(child: Container()),
            if (model.selectedLanguageIndex == index)
              Text(
                "(Currently Selected)",
                style: bodyTextStyle1.copyWith(
                  color: model.selectedLanguageIndex == index
                      ? kCoralColor
                      : kBlackColor,
                  fontSize: 10.sp,
                  letterSpacing: -0.2,
                  height: 2.h,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
