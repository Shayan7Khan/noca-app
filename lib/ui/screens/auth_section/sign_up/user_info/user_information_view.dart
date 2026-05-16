import 'dart:io';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/sized_box_extension_core.dart';
import 'package:noca/core/models/other_models/gender_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/default_image.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/ui/custom_widgets/other/app_logo.dart';
import 'package:noca/ui/custom_widgets/other/sub_heading.dart';
import 'package:noca/ui/custom_widgets/common_ui/auth_ui.dart';
import 'package:noca/ui/custom_widgets/other/heading_widget.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/input_text_field.dart';
import 'package:noca/ui/screens/auth_section/sign_up/user_info/user_information_view_model.dart';
import 'package:noca/ui/screens/auth_section/sign_up/widgets/progress_indicator.dart';

class UserInformationView extends StatelessWidget {
  const UserInformationView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
        create: (BuildContext context) => UserInfoViewModel(context),
        child:
            Consumer<UserInfoViewModel>(builder: (context, viewModel, child) {
          // viewModel.getGenders();
          return AuthUi(
            child: CustomProgressIndicator(
              isLoading: viewModel.state == ViewState.busy,
              child: Scaffold(
                body: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: viewModel.state == ViewState.busy
                        ? Container()
                        : Form(
                            key: viewModel.formKey,
                            child: SingleChildScrollView(
                                child: Column(
                              children: <Widget>[
                                const AppLogoWidget(),
                                const HeadingWidget(text: kAlmostThere),
                                const SubHeadingWidget(
                                    text: kTellABoutYourself),
                                const SignUpStepWidget(
                                    stepNumber: 3, fillPercent: 0.75),
                                33.0.heightSizeBox,

                                profileImage(context, viewModel),

                                33.0.heightSizeBox,

                                ///dob
                                InkWell(
                                  child: InputTextFormField(
                                    readOnly: true,
                                    prefix: Text(
                                      "* ",
                                      style: TextStyle(
                                          color: kCoralColor, fontSize: 18.sp),
                                    ),
                                    // enabled: false,
                                    onTap: () async {
                                      final date =
                                          await _selectDateOfBirth(context);
                                      if (date != null) {
                                        viewModel.signUpBody.dob = date;
                                        viewModel.dobCtrl.text = date;
                                      }
                                    },

                                    hintText: 'Date of Birth',
                                    obscureText: false,
                                    // focusNode: false,
                                    controller: viewModel.dobCtrl,
                                    validator: (val) {
                                      if (val.toString().trim().length < 3) {
                                        return 'Please select date of birth';
                                      } else {
                                        return null;
                                      }
                                    },
                                  ),
                                ),

                                ///other fields
                                const InputFields(),
                                14.0.heightSizeBox,

                                ///gender
                                DynamicDropDown(
                                  genders: viewModel.genders,
                                  onChange: (val) {
                                    for (var element in viewModel.genders) {
                                      if (element.type == val) {
                                        viewModel.signUpBody.genderId =
                                            element.id;
                                      }
                                    }
                                    viewModel.log
                                        .w(viewModel.signUpBody.genderId);
                                  },
                                ),
                                14.0.heightSizeBox,

                                ///about me
                                InputTextFormField(
                                  hintText: 'About Me',
                                  obscureText: false,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  maxLines: 3,
                                  maxLength: 120,
                                  controller: viewModel.aboutMeCtrl,
                                  onChanged: (val) =>
                                      viewModel.signUpBody.aboutMe = val,
                                  validator: (val) => null,
                                ),

                                ///continue button
                                SizedBox(height: 30.h),
                                CustomButton(
                                  text: 'Continue',
                                  onPressed: () {
                                    if (viewModel.formKey.currentState!
                                        .validate()) {
                                      viewModel.formKey.currentState!.save();
                                      // print("yes");
                                      viewModel.setUserInfo();
                                    }
                                  },
                                ),
                                SizedBox(height: 14.h),

                                ///
                                TextButton(
                                  onPressed: () {
                                    GoRouter.of(context)
                                        .go(AppRoutes.interestPath);
                                    // Get.offAll(const InterestView(),
                                    //     transition: Transition.leftToRight);
                                  },
                                  child: Text(
                                    "I'll add this later",
                                    style: link1TextStyle.copyWith(
                                      // color: kCaribbeanCurrentColor,
                                      // fontSize: 16.sp,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            )),
                          ),
                  ),
                ),
              ),
            ),
          );
        }));
  }

  Stack profileImage(BuildContext context, UserInfoViewModel viewModel) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        viewModel.imageFile != null
            ? CircleAvatar(
                radius: 45.r,
                backgroundImage: FileImage(
                  File(viewModel.imageFile!.path),
                ),
              )
            : DefaultImageContainer(height: 100.h, width: 100.w),
        //
        Positioned(
          bottom: -4,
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
                  height: 20.h,
                  width: 20.w,
                )),
          ),
        ),
      ],
    );
  }

  showBottomSheet(BuildContext context, UserInfoViewModel model) {
    showModalBottomSheet<void>(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
      ),
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(height: 30.h),
          ListTile(
            onTap: () async {
              GoRouter.of(context).pop();
              await model.getImageFromGallery();
              // setState(() {});
            },
            title: const Text("Gallery"),
            leading: const Icon(Icons.image),
          ),
          const Divider(
            height: 0,
            color: kCyanBlueColor,
          ),
          ListTile(
            onTap: () async {
              GoRouter.of(context).pop();
              await model.getImageFromCamera();
              // setState(() {});
            },
            title: const Text("Camera"),
            leading: const Icon(Icons.camera),
          ),
        ],
      ),
    );
  }

  _selectDateOfBirth(context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (context, child) => Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kCoralColor, // header background color
              onPrimary: kNileBlueColor, // header text color
              onSurface: kBlackColor, // body text color
            ),
            textButtonTheme: Theme.of(context).textButtonTheme,
          ),
          child: child ?? const SizedBox()),
    );
    if (pickedDate != null) {
      String formattedDate = DateFormat('MMM d, yyyy').format(pickedDate);
      return formattedDate;
    }
  }
}

class InputFields extends StatelessWidget {
  const InputFields({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserInfoViewModel>(
      builder: (context, model, child) => Padding(
        padding: EdgeInsets.only(top: 14.h),
        child: Column(
          children: [
            InputTextFormField(
              hintText: 'Lives In',
              obscureText: false,
              onChanged: (val) => model.signUpBody.hometown = val,
              controller: model.townCtrl,
              validator: (val) => null,
              readOnly: true,
              onTap: () async {
                String? liveIn = await GoRouter.of(context)
                    .push(AppRoutes.searchHomeTownPath, extra: {
                  "listOfCities": null,
                  "userPlace": null,
                  "isSignup": true,
                  "isLiveIn": false,
                  "isUpdate": false,
                });
                if (liveIn != null) {
                  model.signUpBody.hometown = liveIn;
                  model.townCtrl.text = liveIn;
                }
              },
            ),
            14.0.heightSizeBox,
            InputTextFormField(
              hintText: 'School',
              obscureText: false,
              controller: model.educationCtrl,
              // onChanged: (val) => model.signUpBody.school?.school = val,
              validator: (val) => null,
              readOnly: true,
              onTap: () async {
                // await showDialog(
                //   context: context,
                //   builder: (context) => AddUpdateEducationDialog(
                //     schoolCtrl: model.schoolCtrl,
                //     degreeCtrl: model.degreeCtrl,
                //     subString: "",
                //     isUpdate: false,
                //   ),
                // );
                await GoRouter.of(context)
                    .push("/add_update_education_dialog", extra: {
                  "schoolCtrl": model.schoolCtrl,
                  "degreeCtrl": model.degreeCtrl,
                  "onAdd": () => null,
                  "subString": "",
                  "isUpdate": false,
                  "onUpdate": () => null,
                  "onDelete": () => null,
                });

                if (model.degreeCtrl.text.trim().isNotEmpty ||
                    model.schoolCtrl.text.trim().isNotEmpty) {
                  model.signUpBody.school?.school =
                      model.schoolCtrl.text.trim();
                  model.signUpBody.school?.degree =
                      model.degreeCtrl.text.trim();

                  if (model.degreeCtrl.text.isEmpty ||
                      model.schoolCtrl.text.isEmpty) {
                    model.educationCtrl.text =
                        "${model.degreeCtrl.text.trim()} ${model.schoolCtrl.text.trim()}"
                            .trim();
                  } else {
                    model.educationCtrl.text =
                        "${model.degreeCtrl.text.trim()} at ${model.schoolCtrl.text.trim()}";
                  }
                } else {
                  model.educationCtrl.text = '';
                }
              },
            ),
            14.0.heightSizeBox,
            InputTextFormField(
              hintText: 'Work',
              obscureText: false,
              controller: model.workCtrl,
              readOnly: true,
              onTap: () async {
                // await showDialog(
                //   context: context,
                //   builder: (context) => AddUpdateWorkDialog(
                //     jobCtrl: model.jobCtrl,
                //     companyCtrl: model.companyCtrl,
                //     subString: "",
                //     isUpdate: false,
                //   ),
                // );
                await GoRouter.of(context)
                    .push("/add_update_experience_dialog", extra: {
                  "jobCtrl": model.jobCtrl,
                  "companyCtrl": model.companyCtrl,
                  "onAdd": () => null,
                  "subString": "",
                  "isUpdate": false,
                  "onUpdate": () => null,
                  "onDelete": () => null,
                });
                if (model.jobCtrl.text.trim().isNotEmpty ||
                    model.companyCtrl.text.trim().isNotEmpty) {
                  model.signUpBody.work?.job = model.jobCtrl.text.trim();
                  model.signUpBody.work?.company =
                      model.companyCtrl.text.trim();
                  if (model.jobCtrl.text.isEmpty ||
                      model.companyCtrl.text.isEmpty) {
                    model.workCtrl.text =
                        "${model.jobCtrl.text.trim()} ${model.companyCtrl.text.trim()}"
                            .trim();
                  } else {
                    model.workCtrl.text =
                        "${model.jobCtrl.text.trim()} at ${model.companyCtrl.text.trim()}";
                  }
                } else {
                  model.companyCtrl.text = '';
                }
              },
              onChanged: (val) => model.signUpBody.work?.job = val,
              validator: (val) => null,
            ),
          ],
        ),
      ),
    );
  }
}

// ignore: must_be_immutable
class DynamicDropDown extends StatelessWidget {
  const DynamicDropDown(
      {super.key, this.onChange, required this.genders, this.selectedGender});
  final List<Gender> genders;
  final Gender? selectedGender;

  final void Function(String?)? onChange;
  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField(
      isExpanded: true,
      value: selectedGender?.type,
      elevation: 2,
      hint: const Text("Select Gender"),
      borderRadius: BorderRadius.circular(10.r),
      iconEnabledColor: _inputBorder(context).hintStyle?.color,
      decoration: InputDecoration(
        constraints: BoxConstraints(maxHeight: 50.h),
        contentPadding: EdgeInsets.symmetric(horizontal: 20.w),
        border: _inputBorder(context).border,
        focusedBorder: _inputBorder(context).border,
        enabledBorder: _inputBorder(context).border,
        hintText: 'gender',
        hintStyle: _inputBorder(context).hintStyle,
        fillColor: kWhiteColor,
      ),
      dropdownColor: kWhiteColor,
      onChanged: onChange,
      items: genders.map<DropdownMenuItem<String>>((Gender value) {
        return DropdownMenuItem<String>(
          value: value.type,
          child: Text(
            value.type ?? "",
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: const Color(0xff0D0F23), fontSize: 13.sp),
          ),
        );
      }).toList(),
    );
  }

  InputDecorationTheme _inputBorder(BuildContext context) =>
      Theme.of(context).inputDecorationTheme.copyWith();
}
