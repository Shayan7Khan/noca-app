import 'dart:io';
import 'package:cached_network_svg_image/cached_network_svg_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/figma_dimension.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/profile_section/edit_profile/edit_profile_view_model.dart';
import 'package:provider/provider.dart';

class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key});

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => EditProfileViewModel(context),
      child: Consumer<EditProfileViewModel>(
        builder: (context, viewModel, child) => CustomProgressIndicator(
          isLoading: viewModel.state == ViewState.busy,
          child: Scaffold(
            backgroundColor: kBackgroundColor,
            resizeToAvoidBottomInset: true,
            body: Form(
              key: viewModel.formKey,
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: Column(
                    children: [
                      Container(
                          height: 60.h,
                          width: MediaQuery.of(context).size.width,
                          color: kWhiteColor),
                      SizedBox(height: 12.h),
                      ProfileInfoSection(viewModel: viewModel),
                      SizedBox(height: 12.h),
                      PersonalInfoSection(viewModel: viewModel),
                      SizedBox(height: 12.h),
                      ProfessionalDetailsSection(viewModel: viewModel),
                      SizedBox(height: 12.h),
                      const InterestsSection(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileInfoSection extends StatelessWidget {
  const ProfileInfoSection({super.key, required this.viewModel});

  final EditProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: kWhiteColor, borderRadius: BorderRadius.circular(8.r)),
      margin: EdgeInsets.symmetric(horizontal: 14.w),
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 15.w),
            child: Row(
              children: [
                TextButton(
                    style: TextButton.styleFrom(
                        padding: EdgeInsets.only(right: 3.w),
                        splashFactory: NoSplash.splashFactory,
                        surfaceTintColor: kTransparentColor,
                        minimumSize: Size.zero,
                        maximumSize: Size(40.w, 30.h)),
                    onPressed: () => GoRouter.of(context).pop(),
                    child: const Icon(Icons.arrow_back_ios,
                        color: kNileBlueColor, size: 16)),
                Text("Edit Profile",
                    style: Theme.of(context).textTheme.displayLarge),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          Stack(
            clipBehavior: Clip.none,
            children: [
              viewModel.profileImageFile != null
                  ? CircleAvatar(
                      radius: 45.r,
                      backgroundImage: FileImage(
                        File(viewModel.profileImageFile!.path),
                      ),
                    )
                  : SizedBox(
                      height: 85.h,
                      width: 85.w,
                      child: NetworkImageWidget(
                        url: viewModel.user.imageUrl.validateNull,
                        height: 85.h,
                        width: 85.w,
                      )),

              //
              Positioned(
                bottom: 0,
                right: -4,
                child: IconButton(
                  padding: const EdgeInsets.all(0),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => showBottomSheet(context, viewModel),
                  icon: CircleAvatar(
                      radius: 14.r,
                      backgroundColor: kWhiteColor,
                      child: Image.asset(
                        kUpdateProfileImage,
                        height: 18.h,
                        width: 18.w,
                      )),
                ),
              ),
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
          Text(
              ("@${viewModel.user.userName ?? "@username"}")
                  .trim()
                  .validateNull,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: kGreyTextColor, height: 18.0.toFigmaHeight(12))),
          SizedBox(height: 12.h),

          ///about us
          Padding(
            padding: EdgeInsets.only(left: 30.w, right: 30.w),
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

          SizedBox(height: 2.h),

          ///edit bio text button
          TextButton(
            onPressed: () {
              GoRouter.of(context).push("/add_update_bio_dialog",
                  extra: {"viewModel": viewModel});
            },
            style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size(100.w, 35.h),
                maximumSize: Size(100.w, 35.h)),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(kUpdateProfileImage, height: 16.h, width: 16.w),
                  // SizedBox(width: 5.w),
                  Text(
                    "Edit Bio",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        height: 18.0.toFigmaHeight(12),
                        fontWeight: FontWeight.w300,
                        color: kLink2Color.withValues(alpha: .8),
                        decoration: TextDecoration.underline,
                        decorationColor: kCyanBlueColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  showBottomSheet(BuildContext context, EditProfileViewModel model) {
    showModalBottomSheet<void>(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
      ),
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(height: 30.h),
          ListTile(
            onTap: () {
              GoRouter.of(context).pop();
              model.getImageFromGallery();
            },
            title: const Text("Gallery"),
            leading: const Icon(Icons.image),
          ),
          const Divider(
            height: 0,
            color: kCyanBlueColor,
          ),
          ListTile(
            onTap: () {
              GoRouter.of(context).pop();
              model.getImageFromCamera();
            },
            title: const Text("Camera"),
            leading: const Icon(Icons.camera),
          ),
        ],
      ),
    );
  }
}

class PersonalInfoSection extends StatelessWidget {
  const PersonalInfoSection({super.key, required this.viewModel});

  final EditProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
          color: kWhiteColor, borderRadius: BorderRadius.circular(8.r)),
      margin: EdgeInsets.symmetric(horizontal: 14.w),
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Personal Info",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      )),
              IconButton(
                onPressed: () {
                  GoRouter.of(context).push("/profile_info_dialog",
                      extra: {"viewModel": viewModel});
                },
                icon: CircleAvatar(
                    radius: 15.r,
                    backgroundColor: kWhiteColor,
                    child: Image.asset(
                      kUpdateProfileImage,
                      height: 15.h,
                      width: 15.w,
                    )),
              )
            ],
          ),

          16.0.heightSizeBox,
          //
          Text("First Name",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: kMetallicSilver)),
          4.0.heightSizeBox,
          Text(
            (viewModel.user.firstName ?? "").trim(),
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: const Color(0xff0D0F23), fontSize: 13.sp),
          ),
          12.0.heightSizeBox,
          //
          Text("Last Name",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: kMetallicSilver)),
          4.0.heightSizeBox,
          Text(
            (viewModel.user.lastName ?? "").trim(),
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: const Color(0xff0D0F23), fontSize: 13.sp),
          ),
          12.0.heightSizeBox,
          //
          Text("Username",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: kMetallicSilver)),
          4.0.heightSizeBox,
          Text(
            viewModel.user.userName ?? "",
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: const Color(0xff0D0F23), fontSize: 13.sp),
          ),
          12.0.heightSizeBox,
          //
          Text("Phone Number",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: kMetallicSilver)),
          4.0.heightSizeBox,
          Text(
            viewModel.user.mobile ?? "",
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: const Color(0xff0D0F23), fontSize: 13.sp),
          ),
          12.0.heightSizeBox,
          //
          Text("Email",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: kMetallicSilver)),
          4.0.heightSizeBox,

          Text(
            viewModel.user.email ?? "",
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: const Color(0xff0D0F23), fontSize: 13.sp),
          ),
          12.0.heightSizeBox,
          //
          Text("Date of Birth",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: kMetallicSilver)),
          4.0.heightSizeBox,
          Text(
            (viewModel.user.dateOfBirth?.validateNull).isEmpty
                ? "not added"
                : viewModel.user.dateOfBirth ?? "",
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: const Color(0xff0D0F23), fontSize: 13.sp),
          ),
          12.0.heightSizeBox,
          //
          Text("Gender",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: kMetallicSilver)),
          4.0.heightSizeBox,
          Text(
            viewModel.user.gender?.type ?? "not added",
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: const Color(0xff0D0F23), fontSize: 13.sp),
          ),
        ],
      ),
    );
  }
}

class ProfessionalDetailsSection extends StatelessWidget {
  const ProfessionalDetailsSection({super.key, required this.viewModel});

  final EditProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Container(
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
            color: kWhiteColor, borderRadius: BorderRadius.circular(8.r)),
        margin: EdgeInsets.symmetric(horizontal: 14.w),
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            "Professional Details",
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontSize: 14.sp),
          ),
          16.0.heightSizeBox,

          ///LIVES IN
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Lives In",
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: kMetallicSilver)),
                    4.0.heightSizeBox,
                    Text(
                      (viewModel.user.livesIn?.placeName ?? "not added"),
                      maxLines: 2,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xff0D0F23), fontSize: 13.sp),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  viewModel.editLivesIn();
                },
                icon: CircleAvatar(
                    radius: 15.r,
                    backgroundColor: kWhiteColor,
                    child: Image.asset(kUpdateProfileImage,
                        height: 15.h, width: 15.w)),
              ),
            ],
          ),
          16.0.heightSizeBox,

          ///CITIES
          Text("My Cities",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: kMetallicSilver)),
          6.0.heightSizeBox,
          (viewModel.user.homeTowns ?? []).isEmpty
              ? Text(
                  "not added",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xff0D0F23), fontSize: 13.sp),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: viewModel.user.homeTowns?.length ?? 0,
                  itemBuilder: (context, index) => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          viewModel.user.homeTowns?[index].placeName ??
                              "not added",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  color: const Color(0xff0D0F23),
                                  fontSize: 13.sp),
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          await GoRouter.of(context)
                              .push(AppRoutes.searchHomeTownPath, extra: {
                            "listOfCities": null,
                            "userPlace": viewModel.user.homeTowns?[index],
                            "isUpdate": true,
                            "isLiveIn": viewModel.user.fkLiveInId ==
                                viewModel.user.homeTowns?[index].id,
                            "isSignup": false,
                          });

                          viewModel.updateUserProfile();
                        },
                        icon: CircleAvatar(
                            radius: 15.r,
                            backgroundColor: kWhiteColor,
                            child: Image.asset(kUpdateProfileImage,
                                height: 15.h, width: 15.w)),
                      )
                    ],
                  ),
                ),

          TextButton(
              onPressed: () async {
                await GoRouter.of(context)
                    .push(AppRoutes.searchHomeTownPath, extra: {
                  "listOfCities": null,
                  "userPlace": null,
                  "isUpdate": false,
                  "isLiveIn": false,
                  "isSignup": false,
                });

                ///get user profile
                viewModel.updateUserProfile();
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                visualDensity: const VisualDensity(vertical: -4),
              ),
              child: Text("+Add City",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: kPrimaryColor,
                      ))),
          16.0.heightSizeBox,

          /////
          //////SCHOOLS
          Text("Schools",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: kMetallicSilver)),
          4.0.heightSizeBox,
          (viewModel.user.schools ?? []).isEmpty
              ? Text(
                  "not added",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xff0D0F23), fontSize: 13.sp),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: viewModel.user.schools?.length ?? 0,
                  itemBuilder: (context, index) => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if ((viewModel.user.schools?[index].schoolName ?? "")
                              .isNotEmpty)
                            Text(
                              (viewModel.user.schools?[index].schoolName ??
                                  "not added"),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: const Color(0xff0D0F23),
                                    fontSize: 13.sp,
                                  ),
                            ),
                          if ((viewModel.user.schools?[index].degree ?? "")
                              .isNotEmpty)
                            Text(
                              viewModel.user.schools?[index].degree ??
                                  "not added",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      color: const Color(0xff0D0F23),
                                      fontSize: 13.sp),
                            ),
                        ],
                      ),
                      buildEditIcon(onPressed: () async {
                        viewModel.schoolCtrl.text =
                            viewModel.user.schools?[index].schoolName ?? "";
                        viewModel.degreeCtrl.text =
                            viewModel.user.schools?[index].degree ?? "";
                        await GoRouter.of(context)
                            .push("/add_update_education_dialog", extra: {
                          "schoolCtrl": viewModel.schoolCtrl,
                          "degreeCtrl": viewModel.degreeCtrl,
                          "onAdd": () => viewModel.addSchool(),
                          "subString":
                              "${viewModel.schoolCtrl.text} at ${viewModel.degreeCtrl.text}",
                          "isUpdate": true,
                          "onUpdate": () => viewModel
                              .updateSchool(viewModel.user.schools![index].id!),
                          "onDelete": () => viewModel
                              .deleteSchool(viewModel.user.schools![index].id!),
                        });
                        viewModel.schoolCtrl.text = "";
                        viewModel.degreeCtrl.text = "";
                      }),
                    ],
                  ),
                  separatorBuilder: (context, index) => 4.0.heightSizeBox,
                ),

          TextButton(
              onPressed: () async {
                await GoRouter.of(context)
                    .push("/add_update_education_dialog", extra: {
                  "schoolCtrl": viewModel.schoolCtrl,
                  "degreeCtrl": viewModel.degreeCtrl,
                  "onAdd": () => viewModel.addSchool(),
                  "subString":
                      "${viewModel.schoolCtrl.text} at ${viewModel.degreeCtrl.text}",
                  "isUpdate": false,
                  "onUpdate": () => null,
                  "onDelete": () => null,
                });
                viewModel.schoolCtrl.text = "";
                viewModel.degreeCtrl.text = "";
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                visualDensity: const VisualDensity(vertical: -4),
              ),
              child: Text("+Add School",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: kPrimaryColor,
                      ))),
          6.0.heightSizeBox,

          ///
          ///WORKS
          Text("Works",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: kMetallicSilver)),
          4.0.heightSizeBox,
          viewModel.user.works.isEmpty
              ? Text(
                  "not added",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xff0D0F23), fontSize: 13.sp),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: viewModel.user.works.length,
                  itemBuilder: (context, index) => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if ((viewModel.user.works[index].company).isNotEmpty)
                            Text(
                              (viewModel.user.works[index].company),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      color: const Color(0xff0D0F23),
                                      height: 19.5 / 13,
                                      fontSize: 13.sp),
                            ),
                          4.0.heightSizeBox,
                          if ((viewModel.user.works[index].job).isNotEmpty)
                            Text(
                              viewModel.user.works[index].job,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xff0D0F23),
                                      height: 18 / 12,
                                      fontSize: 12.sp),
                            ),
                        ],
                      ),
                      buildEditIcon(onPressed: () async {
                        viewModel.jobCtrl.text =
                            viewModel.user.works[index].job;
                        viewModel.companyCtrl.text =
                            viewModel.user.works[index].company;
                        //
                        await GoRouter.of(context)
                            .push("/add_update_experience_dialog", extra: {
                          "jobCtrl": viewModel.jobCtrl,
                          "companyCtrl": viewModel.companyCtrl,
                          "onAdd": () => viewModel.addWork(),
                          "subString":
                              "${viewModel.jobCtrl.text} at ${viewModel.companyCtrl.text}",
                          "isUpdate": true,
                          "onUpdate": () => viewModel
                              .updateWork(viewModel.user.works[index].id!),
                          "onDelete": () => viewModel
                              .deleteMyWork(viewModel.user.works[index].id!),
                        });
                        viewModel.jobCtrl.text = "";
                        viewModel.companyCtrl.text = "";
                      }),
                    ],
                  ),
                  separatorBuilder: (context, index) => 4.0.heightSizeBox,
                ),
          TextButton(
              onPressed: () async {
                await GoRouter.of(context)
                    .push("/add_update_experience_dialog", extra: {
                  "jobCtrl": viewModel.jobCtrl,
                  "companyCtrl": viewModel.companyCtrl,
                  "onAdd": () => viewModel.addWork(),
                  "subString":
                      "${viewModel.jobCtrl.text} at ${viewModel.companyCtrl.text}",
                  "isUpdate": false,
                  "onUpdate": () => null,
                  "onDelete": () => null,
                });

                viewModel.jobCtrl.text = "";
                viewModel.companyCtrl.text = "";
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                visualDensity: const VisualDensity(vertical: -4),
              ),
              child: Text("+Add Work",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: kPrimaryColor,
                      ))),
        ]));
  }

  buildEditIconWidget({void Function()? onPressed}) {
    return IconButton(
      onPressed: onPressed,
      icon: Container(
          decoration: BoxDecoration(
              color: kWhiteColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: kBlackColor.withValues(alpha: 0.1),
                  spreadRadius: 1,
                  blurRadius: 1,
                  offset: const Offset(0, 1),
                ),
              ]),
          child: CircleAvatar(
              radius: 15.r,
              backgroundColor: kWhiteColor,
              child:
                  Image.asset(kUpdateProfileImage, height: 15.h, width: 15.w))),
    );
  }

  buildEditIcon({void Function()? onPressed}) {
    return IconButton(
      onPressed: onPressed,
      icon: CircleAvatar(
          radius: 15.r,
          backgroundColor: kWhiteColor,
          child: Image.asset(kUpdateProfileImage, height: 15.h, width: 15.w)),
    );
  }
}

class InterestsSection extends StatelessWidget {
  const InterestsSection({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<EditProfileViewModel>(
      builder: (context, viewModel, child) => Container(
        width: MediaQuery.of(context).size.width,
        margin: EdgeInsets.symmetric(horizontal: 14.w),
        padding: EdgeInsets.all(14.h),
        decoration: BoxDecoration(
            color: kWhiteColor, borderRadius: BorderRadius.circular(8.r)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Interests",
                style: bodyTextStyle.copyWith(
                    color: kBlackColor, fontSize: 14.sp)),
            SizedBox(height: 18.h),
            Wrap(
              runAlignment: WrapAlignment.end,
              spacing: 10.w,
              runSpacing: 14.h,
              children: List.generate(
                viewModel.selectedInterestsList.length + 1,
                (index) {
                  return viewModel.selectedInterestsList.length == index
                      ? ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: kWhiteColor,
                              shadowColor: kTransparentColor,
                              padding: EdgeInsets.zero,
                              visualDensity: const VisualDensity(vertical: -4)),
                          onPressed: () => GoRouter.of(context)
                              .push("/interest_dialog", extra: {
                            "viewModel": viewModel,
                            "interestList": viewModel.interestList,
                            "selectedInterestsList":
                                viewModel.selectedInterestsList
                          }),
                          child: buildInterestItem("+ Add new", "",
                              isButton: true),
                        )
                      : buildInterestItem(
                          viewModel
                              .selectedInterestsList[index].title.validateNull,
                          viewModel.selectedInterestsList[index].imageUrl
                              .validateNull);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildInterestItem(String title, String imageUrl,
      {bool isButton = false}) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 14.w),
      decoration: BoxDecoration(
        color: isButton ? kCoralColor : kCyanBlueColor,
        gradient: isButton
            ? const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                stops: [0.1, 0.9],
                colors: [kCoralColor, kSandyBrownColor],
              )
            : null,
        borderRadius: BorderRadius.circular(50.r),
      ),
      child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            if (isButton) ...[
              Text(
                title,
                style: bodyTextStyle.copyWith(
                  fontSize: 12.sp,
                  color: isButton ? kWhiteColor : kNileBlueColor,
                ),
              ),
            ],
            if (!isButton) ...[
              SizedBox(
                width: 14.w,
                child: CachedNetworkSVGImage(
                  imageUrl,
                  width: 14.w,
                ),
              ),
              SizedBox(width: 7.w),
              Text(
                title,
                style: bodyTextStyle.copyWith(
                  fontSize: 12.sp,
                  color: kNileBlueColor,
                ),
              ),
            ]
          ]),
    );
  }
}
