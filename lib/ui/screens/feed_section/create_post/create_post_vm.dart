import 'package:ffloat_nullsafety/ffloat_nullsafety.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/body/post_body.dart';
import 'package:noca/core/models/other_models/pin_location_model.dart';
import 'package:noca/core/models/responses/invite_response.dart';
import 'package:noca/core/models/responses/post_type_response.dart';
import 'package:noca/core/models/responses/post_visibility_response.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/location_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/dialogs/auth_dialog.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';

//T0d0: Fix linter issues (camelCase and spellings)
class CreatePostViewModel extends BaseViewModel {
  ///log
  Logger log = CustomLogger(className: 'InviteViewModel');

  ///services
  final DatabaseService _dbService = locator<DatabaseService>();
  final AuthService authService = locator<AuthService>();

  ///objects
  LatLng? myLatLng;
  late LatLng? latLng;
  Position? currentPosition;
  String? postLocationAddress;
  PostTypeResponse? postTypeRes;
  late InviteResponse inviteRes;
  PostBody postBody = PostBody();
  DateTime expiryTimeSet = DateTime.now();
  PinLocation pinLocation = PinLocation();
  PostVisibilityResponse? visibilityOptions;
  PostLocation postLocation = PostLocation();
  LocationService locationService = LocationService();

  ///bool
  bool isButtonEnabled = false;
  bool isVisibilityLoaded = false;
  bool isMoreOptionExplored = false;

  ///int
  int mapId = 1;
  int expiryIndexSelected = 3;
  int selectedVisibleIndex = 1;

  ///strings
  String? postTypeName;
  String? postAddress = '';

  ///controllers
  FFloatController popOverController = FFloatController();
  TextEditingController eventDescriptionCtrl = TextEditingController();
  DraggableScrollableController draggableScrollableController =
      DraggableScrollableController();
  late BuildContext context;

  ///constructor
  CreatePostViewModel(this.context) {
    initialSetup();
  }

  ///init
  void initialSetup() {
    ///step 1 : get post types
    getPostType();

    ///step 2:get post visibility types
    getPostVisibilityOption();

    ///step 3: set default expiry time
    toggleExpiryTime(3);

    ///step 4: get current location
    getCurrentLocation();
  }

  ///
  void getCurrentLocation() async {
    // Check if user profile is available before proceeding with location services
    final authService = locator<AuthService>();
    if (authService.userProfile == null ||
        authService.userProfile?.id == null ||
        authService.userProfile?.id == 0) {
      log.w("Cannot get current location: User profile not available");
      notifyListeners();
      return;
    }

    ///step 1: get location position
    currentPosition = await locationService.getCurrentLocation(context);
    log.w(currentPosition);

    ///step 2: set location LatLng
    myLatLng = getLatLng();
    pinLocation.latLng = myLatLng;
    postBody.postLocation = postLocation;
    postBody.postLocation?.latitude = pinLocation.latLng?.latitude;
    postBody.postLocation?.longitude = pinLocation.latLng?.longitude;
    notifyListeners();

    ///step 3: get location name
    getLocationName();
  }

  getLatLng() {
    return LatLng(currentPosition!.latitude, currentPosition!.longitude);
  }

  getLocationName() async {
    log.w("@getLocationName ======> $myLatLng");
    pinLocation.address = await locationService.getAddressFromLatLng(myLatLng);

    log.w("@getLocationName ======> ${pinLocation.address}");

    ///set map info
    setPostAddressInfo();
    notifyListeners();
  }

  void setPostAddressInfo() {
    //assign map information
    postLocation.googleMapId = mapId;
    postLocation.name = pinLocation.address;
    notifyListeners();
  }

  ///default index 1 will be visibility option
  void setPostVisibilityIndex(int index) {
    log.w(index);

    ///
    selectedVisibleIndex = index;

    ///
    postBody.fkPostVisibilityOptionId =
        (visibilityOptions?.options.validateNull[index - 1].id ?? 1);
    log.w(postBody.fkPostVisibilityOptionId);
    notifyListeners();
  }

  ///
  void toggleVisibleOptions(int optnIndex) {
    log.w(optnIndex);

    ///toggle visibility
    for (int index = 0; index < getVisOptionLength(); index++) {
      ///check selected index in list
      if (index == optnIndex) {
        visibilityOptions?.options.validateNull[index].isSelect =
            !visibilityOptions!.options.validateNull[index].isSelect;
      } else {
        visibilityOptions?.options.validateNull[index].isSelect = false;
      }
    }
    notifyListeners();
  }

  int getVisOptionLength() {
    return visibilityOptions!.options.validateNull.length;
  }

  ///set post type
  void togglePostType(String? typeName) {
    log.w(typeName);
    postTypeName = typeName.validateNull;

    //set post id
    for (var element in postTypeRes!.postType.validateNull) {
      if (element.name == typeName) {
        //set post id of selected postType
        postBody.postTypeId = element.id;
        log.w(element.id);
        continue;
      }
    }
    notifyListeners();
  }

  ///toggle
  void toggleMoreOption() {
    isMoreOptionExplored = !isMoreOptionExplored;
    notifyListeners();
  }

  ///
  void toggleExpiryTime(int index) {
    expiryIndexSelected = index;

    int hours = 0;
    int days = 0;

    switch (index) {
      case 4:
        break;
      case 1:
        hours = 1;
        break;
      case 2:
        days = 1;
        break;
      case 3:
        days = 3;
        break;
    }

    DateTime timestamp = DateTime.now();
    DateTime newDate = timestamp.add(Duration(hours: hours, days: days));
    log.d(newDate);
    expiryTimeSet = newDate;

    ///
    int date = newDate.millisecondsSinceEpoch;

    ///date convert to second sinceEpoch
    postBody.expiryAt = "${(date ~/ 1000).toInt()}";
    log.d(postBody.expiryAt);
    notifyListeners();
  }

  // LatLng? locationLatLng;
  Future<void> getLocationAddress(BuildContext context) async {
    pinLocation =
        await GoRouter.of(context).push(AppRoutes.pinLocPath) as PinLocation;
    // Get.to(() => PinLocationView());
    log.d("@getLocationAddress ========>");
    log.d(pinLocation.address);

    ///if already location is not searched, then find out address from latLng
    if (pinLocation.isLocationSearched == false) {
      if (validateLatLng()) {
        pinLocation.address =
            await locationService.getAddressFromLatLng(pinLocation.latLng);
      }
    }

    ///
    setPostAddressInfo();
    notifyListeners();
  }

  validateLatLng() {
    return pinLocation.latLng == null ? false : true;
  }

  void toggleButton() {
    isButtonEnabled =
        postBody.description.validateNull.trim().isNotEmpty ? true : false;
    notifyListeners();
  }

  Future<void> requestPostCreation() async {
    postBody.postLocation = postLocation;

    if (postBody.postLocation?.latitude == null ||
        postBody.postLocation?.longitude == null) {
      Fluttertoast.showToast(
        msg: "Please select location",
        backgroundColor: kPrimaryColor,
      );
      return;
    }

    log.d("@postCreation =====> ");
    log.d(postBody.toJson());
    setState(ViewState.busy);
    try {
      inviteRes = await _dbService.createNewPost(postBody);
      if (inviteRes.success) {
        GoRouter.of(context).pop();
      } else {
        Fluttertoast.showToast(msg: inviteRes.error.validateNull);
        // getErrorDialog();
      }
    } catch (e, s) {
      log.e('@CreateInviteViewModel createInvite exception $e');
      log.e(s);
    }
    setState(ViewState.idle);
    notifyListeners();
  }

  getErrorDialog() {
    return showDialog(
        context: context,
        builder: (context) => AuthDialog(
            title: 'Error',
            message: inviteRes.error.validateNull,
            onTap: () {}));
  }

  ///get post visibility options
  void getPostVisibilityOption() async {
    try {
      ///get options
      visibilityOptions = await _dbService.getPostVisibilityOption();
      if (visibilityOptions != null) {
        ///if success
        if (visibilityOptions!.success &&
            visibilityOptions!.options!.length >= 2) {
          ///select first one by default
          visibilityOptions!.options.validateNull[0].isSelect = true;

          ///set to true
          isVisibilityLoaded = true;

          ///default index 1
          setPostVisibilityIndex(1);
        }
      }
    } catch (s) {
      log.e('@CreateInviteViewModel getPostVisibilityOption exception');
      log.e(s);
    }
    notifyListeners();
  }

  bool isPostTypeLoaded = false;

  ///get post types
  void getPostType() async {
    try {
      ///get types
      postTypeRes = await _dbService.getPostType();
      isPostTypeLoaded = true;
      if ((postTypeRes?.postType).validateNull.isNotEmpty) {
        (postTypeRes?.postType).validateNull.removeWhere(
              (element) => element.name == "Event",
            );

        (postTypeRes?.postType).validateNull[0].isSelect = true;
      }

      ///if not null then set default post type to first one
      if (validatePostType()) togglePostType(getDefaultPostType());
    } catch (e, s) {
      log.e('@CreateInviteViewModel getPostType exception $e');
      log.e(s);
    }

    notifyListeners();
  }

  ///check if postTypes null or not
  validatePostType() {
    ///
    /// 'extension' is use on '[post type]' list, to check null and return true if it has data otherwise false
    return postTypeRes?.postType.isNotEmpty;
  }

  ///set default value for post type
  String getDefaultPostType() {
    //default postType is first one
    return postTypeRes!.postType.validateNull.first.name.validateNull;
  }
}
