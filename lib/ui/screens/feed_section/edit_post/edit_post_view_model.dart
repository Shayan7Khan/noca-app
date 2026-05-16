import 'package:ffloat_nullsafety/ffloat_nullsafety.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/models/body/post_body.dart';
import 'package:noca/core/models/other_models/pin_location_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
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

class EditPostViewModel extends BaseViewModel {
  ///log
  Logger log = CustomLogger(className: 'EditPostViewModel');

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
  TextEditingController postDescriptionCtrl = TextEditingController();
  DraggableScrollableController draggableScrollableController =
      DraggableScrollableController();

  PostModel currentPost;
  late BuildContext context;

  ///constructor
  EditPostViewModel(this.currentPost, this.context) {
    log.w("currentPost.toJson()");
    log.w(currentPost.expireAt);
    initialSetup();
  }

  ///init
  void initialSetup() {
    ///step 1 : get post types
    getPostType();

    ///step 2:get post visibility types
    getPostVisibilityOption();

    ///step 3: set default expiry time
    // postBody.expiryAt
    // toggleExpiryTime(3);
    setCurrentExpiryTime();

    ///step 4:
    ///desc
    setCurrentPostDescription();

    ///step 5:
    ///location
    setCurrentPostLocation();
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

  String currentExpireTime = '0';

  currentPostExpireTime(String time) {
    currentExpireTime = time;
  }

  setCurrentExpiryTime() {
    expiryIndexSelected = 4;

    String? timestamp = currentPost.expireAt;
    print("timestamp of datetime ===> $timestamp");

    if (timestamp != null) {
      // Convert the string to DateTime
      // Define the custom format
      DateFormat format = DateFormat("dd MMM, yyyy hh:mm a");

      // Parse the date string
      DateTime date = format.parse(timestamp);
      //

      // Convert to milliseconds since epoch
      int millisecondsSinceEpoch = date.millisecondsSinceEpoch;
      postBody.expiryAt = "${(millisecondsSinceEpoch ~/ 1000).toInt()}";
      currentPostExpireTime(millisecondsSinceEpoch.toString());
    }

    notifyListeners();
  }

  // String

  ///desc
  setCurrentPostDescription() {
    postBody.description = currentPost.description;
    postDescriptionCtrl.text = currentPost.description.validateNull;
    notifyListeners();
  }

  ///post location
  setCurrentPostLocation() {
    postLocation.googleMapId = mapId;
    postLocation.name = currentPost.postLocation?.name;
    pinLocation.address = currentPost.postLocation?.name;
    notifyListeners();
  }

  ///
  void getCurrentLocation() async {
    ///step 1: get location position
    currentPosition = await locationService.getCurrentLocation(context);

    ///step 2: set location LatLng
    myLatLng = getLatLng();
    pinLocation.latLng = myLatLng;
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
    notifyListeners();
  }

  ///
  void toggleVisibleOptions(int optnIndex) {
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
  void setPostType(String? typeName) {
    postTypeName = typeName.validateNull;

    //set post id
    for (var element in postTypeRes!.postType.validateNull) {
      if (element.name == typeName) {
        //set post id of selected postType
        postBody.postTypeId = element.id;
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

    ///
    int date = newDate.millisecondsSinceEpoch;

    ///date convert to second sinceEpoch
    postBody.expiryAt = "${(date ~/ 1000).toInt()}";
    currentPostExpireTime(date.toString());
    log.d(postBody.expiryAt);
    notifyListeners();
  }

  // LatLng? locationLatLng;
  Future<void> getLocationAddress() async {
    pinLocation = await GoRouter.of(context)
        .push("${AppRoutes.feedPath}${AppRoutes.pinLocPath}") as PinLocation;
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

  getErrorDialog() {
    return showDialog(
      builder: (BuildContext context) => AuthDialog(
          title: 'Error', message: inviteRes.error.validateNull, onTap: () {}),
      context: context,
    );
  }

  ///get post visibility options
  void getPostVisibilityOption() async {
    // try {
    ///get options
    visibilityOptions = await _dbService.getPostVisibilityOption();
    if (visibilityOptions != null) {
      ///if success
      if ((visibilityOptions?.success ?? false) &&
          (visibilityOptions?.options?.length ?? 0) >= 2) {
        log.w("currentPost.toJson()");
        log.w(currentPost.toJson());

        log.w(
            "@previous visibility id index is =====> ${postVisibilityInd(currentPost.fkPostVisibilityOptionId ?? 0)}");

        ///select first one by default
        (visibilityOptions?.options ??
                [])[postVisibilityInd(currentPost.fkPostVisibilityOptionId!)]
            .isSelect = true;

        postBody.fkPostVisibilityOptionId =
            currentPost.fkPostVisibilityOptionId;

        // log.w("postBody.fkPostVisibilityOptionId");
        // log.w(postBody.fkPostVisibilityOptionId);

        int visibIndex =
            postVisibilityInd(currentPost.fkPostVisibilityOptionId ?? 0);

        log.w("@visibIndex");
        log.w(visibIndex);

        postBody.fkPostVisibilityOptionId =
            visibilityOptions?.options?[visibIndex].id ?? 0;
        log.w("@optionId");
        log.w(postBody.fkPostVisibilityOptionId);
        selectedVisibleIndex = visibIndex;

        ///set to true
        isVisibilityLoaded = true;
      }
    }
    // } catch (s) {
    //   log.e('@CreateInviteViewModel getPostVisibilityOption exception');
    //   log.e(s);
    // }
    notifyListeners();
  }

  ///get post types
  void getPostType() async {
    try {
      ///get types
      postTypeRes = await _dbService.getPostType();
      notifyListeners();

      ///if not null then set default post type to first one
      if (validatePostType()) {
        // log.w("currentPost.postType?.id");
        // log.w(currentPost.postType?.id);
        setPostType(getCurrentPostType(currentPost.fkPostTypeId ?? 0));
      }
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

  String getCurrentPostType(int postTypeId) {
    log.w(postTypeId);

    ///find the post type and assign
    var result = (postTypeRes?.postType ?? [])
        .indexWhere((element) => element.id == postTypeId);
    if (postTypeRes?.postType == null) {
      return "";
    } else {
      return postTypeRes?.postType?[result].name ?? "";
    }
  }

  getCurrentPostVisibilityOptionIndex(int visibilityOptionId) {
    var result = visibilityOptions?.options.validateNull
        .indexWhere((element) => element.id == visibilityOptionId);
    log.w("@result");
    log.w(result);
    return ((result ?? 0));
  }

  postVisibilityInd(int visibilityOptionId) {
    // visibilityOptions
    var result = (visibilityOptions?.options ?? [])
        .indexWhere((element) => element.id == visibilityOptionId);
    log.w("@result");
    log.w(result);
    return result;
  }

  Future<void> updatePost() async {
    setState(ViewState.busy);
    postBody.postLocation = postLocation;
    final res = await _dbService.updatePost(currentPost.id ?? 0, postBody);
    if (res["success"]) {
      Fluttertoast.showToast(msg: "Post Updated Successfully");
      GoRouter.of(context).pop();
    } else {
      Fluttertoast.showToast(msg: "Post Update Failed");
    }

    setState(ViewState.idle);
    notifyListeners();
  }

  getRequestSuccessDialogue(String desc, String title) {
    GoRouter.of(context).push("/responseDialog", extra: {
      'title': title,
      'subTitle': desc,
      'imageUrl': kLottieSuccess,
      'buttonText': 'Ok',
      'onPressed': () {
        GoRouter.of(context).pop();
      },
      'isLottie': true
    });
  }
}
