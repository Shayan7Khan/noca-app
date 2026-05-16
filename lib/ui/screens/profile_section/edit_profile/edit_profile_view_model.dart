import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/edit_options.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/bool.extension.core.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/body/interest_body.dart';
import 'package:noca/core/models/body/signup_body.dart';
import 'package:noca/core/models/body/update_profile_body.dart';
import 'package:noca/core/models/other_models/gender_model.dart';
import 'package:noca/core/models/other_models/interest_model.dart';
import 'package:noca/core/models/other_models/user_place_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/gender_response.dart';
import 'package:noca/core/models/responses/maps_api_response/places_response.dart';
import 'package:noca/core/models/responses/update_profile_response.dart';
import 'package:noca/core/models/responses/upload_file_response.dart';
import 'package:noca/core/models/responses/user_interest_response.dart';
import 'package:noca/core/models/responses/user_profile_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/repo/profile_repository/profile_repository.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/file_picker_service.dart';
import 'package:noca/core/services/location_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/dialogs/auth_dialog.dart';
import 'package:noca/ui/custom_widgets/other/phone_text_field.dart';

class EditProfileViewModel extends BaseViewModel {
  ///log
  final log = CustomLogger(className: 'EditProfileViewModel');

  GlobalKey<FormState> personalInfoFormKey = GlobalKey<FormState>();

  ///services

  final DatabaseService _dbService = locator<DatabaseService>();
  final LocationService locationService = LocationService();
  final FilePickerService _filePickerService = locator<FilePickerService>();
  final _authService = locator<AuthService>();
  final _profileRepo = locator<ProfileRepository>();

  ///lists
  List<int> selectedInterestIdsList = [];
  List<InterestModel> selectedInterestsList = [];

  ///objects
  late User user;
  File? imageFile;
  FocusNode focusNode = FocusNode();
  InterestBody body = InterestBody();
  UpdateProfileBody updateProfileBody =
      UpdateProfileBody(homeTowns: [], schools: [], works: []);

  ///keys
  final formKey = GlobalKey<FormState>();

  ///response objects
  UserInterestResponse? response;

  ///enum
  EditOptions selectedEditOption = EditOptions.none;

  ///text controllers
  TextEditingController dobCtrl = TextEditingController();
  TextEditingController fNameCtrl = TextEditingController();
  TextEditingController lNameCtrl = TextEditingController();
  TextEditingController userNameCtrl = TextEditingController();
  TextEditingController phoneCtrl = TextEditingController();
  TextEditingController emailCtrl = TextEditingController();
  TextEditingController aboutMeCtrl = TextEditingController();
  TextEditingController schoolCtrl = TextEditingController();
  TextEditingController degreeCtrl = TextEditingController();
  TextEditingController jobCtrl = TextEditingController();
  TextEditingController companyCtrl = TextEditingController();

  List<TextEditingController> listOfHomeControllers = [];
  List<TextEditingController> listOfSchoolControllers = [];
  List<TextEditingController> listOfWorkControllers = [];

  late Place selectedLiveIn;

  ///
  int selectedIndexHome = -1;
  int selectedIndexSchool = -1;
  int selectedIndexWork = -1;
  int phoneLength = 0;
  String? aboutMe;

  ///
  FocusNode homeFocusNode = FocusNode();
  FocusNode focusNodeSchool = FocusNode();
  FocusNode focusNodeWork = FocusNode();

  ///bool
  bool profileUpdated = false;
  bool isInterestDataLoaded = false;

  late BuildContext context;

  ///constructor
  EditProfileViewModel(this.context) {
    // Initialize user synchronously first to avoid LateInitializationError
    user = _authService.userProfile!;

    init();
    getGenders();
    updateMyBio();
    setPersonalInformation();
  }

  updateMyBio() {
    if (user.aboutMe.isNotEmpty) aboutMeCtrl.text = user.aboutMe ?? '';
    notifyListeners();
  }

  ///init
  init() async {
    updateUserProfile();

    initialsSetUserInfo();
    initializeUserInterests();
    fetchAllInterests();
    notifyListeners();
  }

  ///selected interests
  void initializeUserInterests() {
    if (_authService.userProfile!.interests.isNotEmpty) {
      //set user interests here
      selectedInterestsList
          .addAll(_authService.userProfile!.interests.validateNull);
      //set user interest ids
      selectedInterestIdsList.addAll(selectedInterestsList.map((e) => e.id!));
    }
    notifyListeners();
  }

  List<Gender> genders = [];

  ///set info
  Future<void> getGenders() async {
    final GenderResponse genderResponse = await _dbService.fetchGenders();
    if (genderResponse.success) {
      genders = genderResponse.body?.genders ?? [];
    }
    notifyListeners();
  }

  ///info
  void initialsSetUserInfo() {
    updateProfileBody =
        UpdateProfileBody.fromUserObj(user, selectedInterestIdsList);
    notifyListeners();
  }

  setPersonalInformation() {
    fNameCtrl.text = user.firstName.validateNull;
    lNameCtrl.text = user.lastName.validateNull;
    userNameCtrl.text = user.userName.validateNull;
    aboutMeCtrl.text = user.aboutMe.validateNull;
    phoneCtrl.text =
        separateCountryCodeAndNumber(user.mobile.validateNull)?.phoneNumber ??
            "";
    emailCtrl.text = user.email.validateNull;
    dobCtrl.text = user.dateOfBirth ?? "";
    notifyListeners();
  }

  List<InterestModel> interestList = [];

  ///fetch interests from api
  fetchAllInterests() async {
    try {
      final interestResponse = await _dbService.getUserInterest();
      interestList = interestResponse.interestList;
      findMyInterests();
      isInterestDataLoaded = true;
    } catch (e) {
      log.e('@EditProfileViewModel/getInterest Exceptions : $e');
    }
    notifyListeners();
  }

  ///find out my selected interests
  void findMyInterests() {
    if (interestList.isEmpty) return;
    for (var interest in interestList.validateNull) {
      for (var selected in selectedInterestIdsList) {
        if (selected == interest.id) {
          interest.itemSelect = true;
        }
      }
    }
    notifyListeners();
  }

  ///toggle interest list
  void toggleItemsInList(InterestModel interest) async {
    log.d("@ ${interest.id}");

    for (var element in selectedInterestsList) {
      ///
      ///step:1, check if exist already in selected interest list
      ///then remove it
      if (interest.id == element.id) {
        selectedInterestsList.removeWhere((item) => item.id == interest.id);

        ///step:2 remove from selected id list
        removeInterestIdsFromList(interest);
        return;
      }
    }

    ///step:2.1, if no add it in lists
    selectedInterestIdsList.add(interest.id!);
    selectedInterestsList.add(interest);

    notifyListeners();
  } ////////////////////////////////////////////

  ///remove id
  void removeInterestIdsFromList(InterestModel interest) {
    List<int> removeItem = [];
    for (var element in selectedInterestIdsList) {
      if (element == interest.id) {
        removeItem.add(element);
      }
    }

    selectedInterestIdsList.removeWhere((item) => removeItem.contains(item));
    notifyListeners();
  }

  ///toggle items
  void toggleUserInterestItems(int index) {
    interestList[index].itemSelect = interestList[index].itemSelect;
    notifyListeners();
  }

  ///focus fields
  void focusTextField() {
    focusNode.canRequestFocus = true;
    focusNode.requestFocus();
    notifyListeners();
  }

  ///unFocus fields
  void unfocusTextField() {
    focusNode.canRequestFocus = false;
    focusNode.unfocus();
    notifyListeners();
  }

  File? profileImageFile;

  /// Get image from Gallery
  void getImageFromGallery() async {
    try {
      File? pickedFile = await _filePickerService.pickImage();
      if (pickedFile != null) {
        profileUpdated = true;
        imageFile = File(pickedFile.path);
        profileImageFile = imageFile;
        uploadFile(pickedFile.path);
      }
    } catch (e) {
      profileUpdated = false;
      log.d(e);
    }
    notifyListeners();
  }

  /// Get image from Camera
  void getImageFromCamera() async {
    File? pickedFile = await _filePickerService.pickImageFromCamera();
    if (pickedFile != null) {
      profileUpdated = true;
      imageFile = pickedFile;
      profileImageFile = imageFile;
      log.d(imageFile);
      uploadFile(pickedFile.path);
    }
    notifyListeners();
  }

  ///upload selected image to database
  Future<void> uploadFile(String imageFile) async {
    log.d("upload image ===>");
    log.d(imageFile);
    if (imageFile.isEmpty) return;

    setState(ViewState.busy);
    try {
      final UploadFileResponse response =
          await _dbService.uploadFileProfilePic(imageFile, isProfilePic: true);

      ///
      if (response.success) {
        updateProfileBody.imageUrl = response.body?.url ?? "";
        _authService.userProfile?.imageUrl = response.body?.url ?? "";
        user.imageUrl = response.body?.url ?? "";
        this.imageFile = null;
        notifyListeners();
      } else {
        setState(ViewState.idle);
        showDialog(
            context: context,
            builder: (context) => AuthDialog(
                title: 'Error', message: response.error ?? "", onTap: () {}));
      }
    } catch (e, s) {
      log.e("Exception ProfileViewModel/uploadFile $e");
      log.e(s);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  // Function to remove duplicates based on the id property
  List<Place> removeDuplicates(List<Place> list) {
    Set<int> seenIds = <int>{};
    List<Place> result = [];

    for (Place obj in list) {
      if (seenIds.add(obj.id!)) {
        // If the ID is not in the set, add the object to the result list
        result.add(obj);
      }
    }

    return result;
  }

  ///GET SELECTED INTERESTS
  getUserSelectedInterests() {
    updateProfileBody.interestId = selectedInterestIdsList;
    notifyListeners();
  }

  ///DIALOG
  profileUpdateDialogue(UpdateProfileResponse response) {
    GoRouter.of(context).push("/responseDialog", extra: {
      "title": "Profile Updated",
      'subTitle': "Profile has been updated",
      'imageUrl': kLottieSuccess,
      'buttonText': "Ok",
      'onPressed': () {
        GoRouter.of(context).pop();
        if (response.body!.isPhoneNumberUpdated.isTrue) {
          GoRouter.of(context).go(AppRoutes.otpPath, extra: {
            'phone': updateProfileBody.mobile.validateNull,
            'id': locator<AuthService>().userProfile!.id,
            'isPhoneUpdate': response.body?.isPhoneNumberUpdated ?? false,
            'phone_id': response.body?.newPhoneNumber?.id ?? 0,
          });
        } else {
          GoRouter.of(context).pop();
        }
      },
      'isLottie': true,
    });
  }

  ///GENDER CHANGE
  void onGenderChange(String val) {
    log.d(val);
    for (var element in genders) {
      if (element.type == val) {
        updateProfileBody.gender = element;
        updateProfileBody.genderId = element.id;
      }
    }
    log.w(updateProfileBody.genderId);
    notifyListeners();
  }

  PlaceApiResponse? placeApiResponse;

  ///FIND HOMETOWN
  findPlace(String placeName) async {
    try {
      placeApiResponse = await locationService.placeAutoComplete(placeName);
      notifyListeners();
      if (placeApiResponse == null) return null;

      if (placeApiResponse?.status == "OK") {
        var prediction = placeApiResponse?.predictions;
        log.d(prediction);
        // isLocationSearched = true;
      }
    } catch (e) {
      log.e("exception findPlace $e");
    }
    return placeApiResponse;
  }

  Future<void> editLivesIn() async {
    await GoRouter.of(context).push(AppRoutes.searchHomeTownPath, extra: {
      "listOfCities": user.homeTowns,
      "userPlace": UserPlace.dummyPlace(),
      "isUpdate": false,
      "isLiveIn": true,
      "isSignup": false,
    });
    setState(ViewState.busy);

    final result = await _profileRepo.getProfile();

    //extracting user from result
    if (result.success && result.data != null) {
      user = result.data!;
      log.d('Profile refreshed from ${result.source}');
    } else {
      log.w('Failed to refresh profile: ${result.errorMessage}');
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  Future<void> deleteCity(int id) async {
    UserProfileResponse res = await _dbService.deleteHomeTown(id);
    if (res.success) {
      log.d("deleted");
      if (res.profile != null) {
        _profileRepo.updateCachedProfile(res.profile!);
      }
    }
    final result = await _profileRepo.getProfile();

    //extracting user from result
    if (result.success && result.data != null) {
      user = result.data!;
      log.d('Profile refreshed from ${result.source}');
    } else {
      log.w('Failed to refresh profile: ${result.errorMessage}');
    }
    notifyListeners();
  }

  Future<void> updateUserProfile() async {
    final result = await _profileRepo.getProfile();

    if (result.success && result.data != null) {
      user = result.data!;
    } else {
      user = _authService.userProfile!;
    }
  }

  Future<void> updateUserBio() async {
    setState(ViewState.busy);
    UserProfileResponse response =
        await _dbService.updateUserBio(aboutMe ?? aboutMeCtrl.text.toString());
    if (response.success) {
      if (response.profile != null) {
        _profileRepo.updateCachedProfile(response.profile!);
        await updateUserProfile();
        updateMyBio();
      }
    } else {
      log.e(response.error);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  //update user personal data
  Future<void> updatePersonalData() async {
    setState(ViewState.busy);

    UpdateProfileResponse response =
        await _authService.updatePersonalData(updateProfileBody);

    if (response.success) {
      if (response.body?.user != null) {
        _profileRepo.updateCachedProfile(response.body!.user!);
        user = response.body!.user!;
        notifyListeners();
        profileUpdateDialogue(response);
      }
    } else {
      log.e(response.error);
    }

    setState(ViewState.idle);
    notifyListeners();
  }

  Future<void> deleteSchool(int id) async {
    setState(ViewState.busy);
    final res = await _dbService.deleteMySchool(id);
    if (res.success) {
      if (res.profile != null) {
        _profileRepo.updateCachedProfile(res.profile!);
        updateUserProfile();
      }
    } else {
      showDialog(
          context: context,
          builder: (context) => AuthDialog(
                title: 'Error',
                message: res.error ?? "",
                onTap: () {},
              ));
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  Future<void> updateSchool(int id) async {
    setState(ViewState.busy);
    final res = await _dbService.updateSchool(
        id, UserSchool(school: schoolCtrl.text, degree: degreeCtrl.text));
    if (res.success) {
      if (res.profile != null) {
        _profileRepo.updateCachedProfile(res.profile!);
        updateUserProfile();
      }
    } else {
      showDialog(
          context: context,
          builder: (context) => AuthDialog(
                title: 'Error',
                message: res.error ?? "",
                onTap: () {},
              ));
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  Future<void> addSchool() async {
    setState(ViewState.busy);
    final res = await _dbService.addSchool(
        UserSchool(school: schoolCtrl.text, degree: degreeCtrl.text));
    if (res.success) {
      if (res.profile != null) {
        _profileRepo.updateCachedProfile(res.profile!);
        updateUserProfile();
      }
    } else {
      showDialog(
          context: context,
          builder: (context) => AuthDialog(
                title: 'Error',
                message: res.error ?? "",
                onTap: () {},
              ));
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  Future<void> addWork() async {
    setState(ViewState.busy);
    final res = await _dbService
        .addMyWork(UserWork(job: jobCtrl.text, company: companyCtrl.text));
    if (res.success) {
      if (res.profile != null) {
        _profileRepo.updateCachedProfile(res.profile!);
        updateUserProfile();
      }
    } else {
      showDialog(
          context: context,
          builder: (context) => AuthDialog(
                title: 'Error',
                message: res.error ?? "",
                onTap: () {},
              ));
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  Future<void> updateWork(int id) async {
    setState(ViewState.busy);
    final res = await _dbService.updateMyWork(
        id, UserWork(job: jobCtrl.text, company: companyCtrl.text));
    if (res.success) {
      if (res.profile != null) {
        _profileRepo.updateCachedProfile(res.profile!);
        updateUserProfile();
      }
    } else {
      showDialog(
          context: context,
          builder: (context) => AuthDialog(
                title: 'Error',
                message: res.error ?? "",
                onTap: () {},
              ));
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  Future<void> deleteMyWork(int id) async {
    setState(ViewState.busy);
    final res = await _dbService.deleteMyWork(id);
    if (res.success) {
      if (res.profile != null) {
        _profileRepo.updateCachedProfile(res.profile!);
        updateUserProfile();
      }
    } else {
      showDialog(
          context: context,
          builder: (context) => AuthDialog(
                title: 'Error',
                message: res.error ?? "",
                onTap: () {},
              ));
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  Future<void> updateInterests(
    List<InterestModel> selected,
    List<InterestModel> updateInterestsList,
  ) async {
    setState(ViewState.busy);
    selectedInterestsList.clear();
    selectedInterestsList = selected;
    interestList.clear();
    interestList = updateInterestsList;
    notifyListeners();

    final res =
        await _dbService.updateInterests(selected.map((e) => e.id!).toList());
    if (res.success) {
      ///
      if (res.profile != null) {
        _profileRepo.updateCachedProfile(res.profile!);
        updateUserProfile();
      }
    } else {
      showDialog(
          context: context,
          builder: (context) => AuthDialog(
                title: 'Error',
                message: res.error ?? "",
                onTap: () {},
              ));
    }
    setState(ViewState.idle);
    notifyListeners();
  }
}
