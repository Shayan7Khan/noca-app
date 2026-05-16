import 'dart:io';
import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:noca/core/constants/api_end_points.dart';
import 'package:noca/core/enums/otp_type.dart';
import 'package:noca/core/models/body/accept_friend_request_body.dart';
import 'package:noca/core/models/body/friend_body.dart';
import 'package:noca/core/models/body/interest_body.dart';
import 'package:noca/core/models/body/post_body.dart';
import 'package:noca/core/models/body/reject_body.dart';
import 'package:noca/core/models/body/reset_password_body.dart';
import 'package:noca/core/models/body/signup_body.dart';
import 'package:noca/core/models/body/update_profile_body.dart';
import 'package:noca/core/models/other_models/apple_auth_object_model.dart';
import 'package:noca/core/models/other_models/profile_settings_model.dart';
import 'package:noca/core/models/responses/accept_friend_req_res.dart';
import 'package:noca/core/models/responses/apple_login_response.dart';
import 'package:noca/core/models/responses/archived_posts_response.dart';
import 'package:noca/core/models/responses/auth_response.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/models/responses/best_friend_response.dart';
import 'package:noca/core/models/responses/chat_response.dart';
import 'package:noca/core/models/responses/create_conversatin_response.dart';
import 'package:noca/core/models/responses/create_group_response.dart';
import 'package:noca/core/models/responses/distance_unit_response.dart';
import 'package:noca/core/models/responses/feedback_response.dart';
import 'package:noca/core/models/responses/friend_request_body.dart';
import 'package:noca/core/models/responses/friend_with_fof_for_group_res.dart';
import 'package:noca/core/models/responses/friends_and_request_response.dart';
import 'package:noca/core/models/responses/friends_with_fof_response.dart';
import 'package:noca/core/models/responses/gender_response.dart';
import 'package:noca/core/models/responses/goup_chat_response.dart';
import 'package:noca/core/models/responses/group_chats_response.dart';
import 'package:noca/core/models/responses/group_info_response.dart';
import 'package:noca/core/models/responses/interest_response.dart';
import 'package:noca/core/models/responses/interest_update_response.dart';
import 'package:noca/core/models/responses/invite_response.dart';
import 'package:noca/core/models/responses/login_google_response.dart';
import 'package:noca/core/models/responses/login_response.dart';
import 'package:noca/core/models/responses/maps_api_response/archived_chats_response.dart';
import 'package:noca/core/models/responses/nearby_friends_response.dart';
import 'package:noca/core/models/responses/notification_response.dart';
import 'package:noca/core/models/responses/notification_status.dart';
import 'package:noca/core/models/responses/other_user_profile_res.dart';
import 'package:noca/core/models/responses/otp_response.dart';
import 'package:noca/core/models/responses/post_response_list_res.dart';
import 'package:noca/core/models/responses/post_responses.dart';
import 'package:noca/core/models/responses/post_type_response.dart';
import 'package:noca/core/models/responses/post_visibility_response.dart';
import 'package:noca/core/models/responses/profile_image_update_response.dart';
import 'package:noca/core/models/responses/register_phone.dart';
import 'package:noca/core/models/responses/search_response.dart';
import 'package:noca/core/models/responses/single_post_response.dart';
import 'package:noca/core/models/responses/unfriend_response.dart';
import 'package:noca/core/models/responses/update_group_response.dart';
import 'package:noca/core/models/responses/update_profile_response.dart';
import 'package:noca/core/models/responses/update_pwd_response.dart';
import 'package:noca/core/models/responses/upload_file_response.dart';
import 'package:noca/core/models/responses/user_info_response.dart';
import 'package:noca/core/models/responses/user_profile_response.dart';
import 'package:noca/core/models/other_models/event_preferences_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/repo/profile_repository/profile_repository.dart';
import 'package:noca/core/services/api_services.dart';
import 'package:noca/locator.dart';

import '../../ui/screens/chat_section/group_chat/widgets/filter_chips.dart';
import '../models/responses/profile_settings_response.dart';

//T0d0: Resolve linter issues (spellings and camelCase)
class DatabaseService {
  final ApiServices _apiServices = locator<ApiServices>();
  final log = CustomLogger(className: 'DatabaseService');
  ProfileRepository get _profileRep => locator<ProfileRepository>();

/////////////////////////////////////////////////////////////////////////////////////
  ///
  ///user profile
  ///
  Future<UserProfileResponse> getUserProfile() async {
    final RequestResponse response =
        await _apiServices.get(endPoint: EndPoints.userProfile);
    return UserProfileResponse.fromJson(response.data);
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///onboarding
  ///
  // Future<OnboardingResponse> getOnboardingData() async {
  //   final RequestResponse response =
  //       await _apiServices.get(endPoint: EndPoints.onBoardingData);
  //   return OnboardingResponse.fromJson(response.data);
  // }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///fcm api's crud
  ///
  Future<dynamic> updateFcmToken(String deviceId, String token) async {
    final response =
        await _apiServices.post(endPoint: EndPoints.fcmToken, data: {
      'device_id': deviceId,
      'fcm_token': token,
    });

    return response;
  }

  ///clear token
  Future<BaseResponse> clearFcmToken(String deviceId) async {
    final RequestResponse response =
        await _apiServices.delete(endPoint: "${EndPoints.fcmToken}/$deviceId");
    return BaseResponse.fromJson(response.data);
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///auth api's
  Future<LoginResponse> loginWithPhoneAndPassword(SignUpBody body) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: EndPoints.login,
      data: body.toJsonLogin(),
    );
    if (!response.success) {
      response.data['error'] = response.error['error'].toString();
    }
    return LoginResponse.fromJson(response.data);
  }

  /// Sign up with google
  Future<GoogleLoginResponse> loginWithGoogle(SignUpBody body) async {
    final RequestResponse response = await _apiServices.post(
        endPoint: EndPoints.loginWithGoogle, data: body.toJsonGoogleAuth());
    return GoogleLoginResponse.fromJson(response.data);
  }

  // /// Sign up with facebook
  // Future<AuthResponse> loginWithFacebook(String accessToken) async {
  //   final RequestResponse response = await _apiServices.post(
  //       endPoint: EndPoints.loginWithFacebook,
  //       data: {'accessToken': accessToken});
  //   return AuthResponse.fromJson(response.data);
  // }

  /// Sign in with apple
  Future<AppleLoginResponse> loginWithApple(AppleAuthObject authObject) async {
    final RequestResponse response = await _apiServices.post(
        endPoint: EndPoints.loginWithApple,
        data: {"auth_code": authObject.authorizationCode});
    return AppleLoginResponse.fromJson(response.data);
  }

  /// Sign up with number and password
  Future<RequestResponse> signup(SignUpBody body) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: EndPoints.signUp,
      data: body.toJsonSignup(),
    );
    return response;
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///Set User Information
  ///
  Future<UserInfoResponse> setUserInfo(SignUpBody body) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: EndPoints.userInfo,
      data: body.toJsonUserInfo(),
    );
    return UserInfoResponse.fromJson(response.data);
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///interests api's curd
  ///
  Future<InterestResponse> getUserInterest() async {
    final RequestResponse response = await _apiServices.get(
      endPoint: EndPoints.interestData,
    );
    return InterestResponse.fromJson(response.data);
  }

  Future<InterestResponse> setUserInterest(InterestBody body) async {
    final RequestResponse response = await _apiServices.post(
        endPoint: EndPoints.userInterest, data: body.toJson());
    if (response.success) _profileRep.getProfile();
    return InterestResponse.fromJson(response.data);
  }

  Future<InterestUpdateResponse> updateUserInterest(InterestBody body) async {
    final RequestResponse response = await _apiServices.post(
        endPoint: EndPoints.userInterest, data: body.toJson());
    if (response.success) _profileRep.getProfile();
    return InterestUpdateResponse.fromJson(response.data);
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///get genders
  ///
  Future<GenderResponse> fetchGenders() async {
    final RequestResponse response = await _apiServices.get(
      endPoint: EndPoints.genders,
    );
    return GenderResponse.fromJson(response.data);
  }

  ///
  ///otp crud
  ///
  Future<VerifyOtpResponse> verifyOtp(String otp, OtpType otpType,
      {int? id, bool isPhoneUpdate = false, int? phoneId}) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: isPhoneUpdate
          ? EndPoints.verifyUpdatePhoneOtp
          : otpType == OtpType.verifySignup
              ? EndPoints.verifyOtp
              : EndPoints.resetPasswordVerify,
      data: isPhoneUpdate
          ? {"phone_number_id": phoneId, 'userId': id, 'otp': otp}
          : otpType == OtpType.verifySignup
              ? {'userId': id, 'otp': otp}
              : {"userId": id, 'token': otp},
    );

    return VerifyOtpResponse.fromJson(response.data);
  }

  Future<BaseResponse> sendOtp(int id, String phone) async {
    final RequestResponse response = await _apiServices.post(
        endPoint: EndPoints.resendOtp, data: {"userId": id, "mobile": phone});
    return BaseResponse.fromJson(response.data);
  }

  Future<BaseResponse> reSendOtp(String phone, String type) async {
    final RequestResponse response = await _apiServices.post(
        endPoint: EndPoints.pResendOtp,
        data: {"email_or_phone_number": phone, "type": type});
    return BaseResponse.fromJson(response.data);
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///password api's crud
  ///
  Future<RequestResponse> resetPassword(ResetPasswordBody body) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: EndPoints.resetPassword,
      data: body.toJsonPhone(),
      // body.type == 'email' ? body.toJsonEmail() :
    );
    return RequestResponse.fromJson(response.data);
  }

  Future<AuthResponse> changePassword(ResetPasswordBody body) async {
    final RequestResponse response = await _apiServices.put(
      endPoint: EndPoints.changePassword,
      data: body.toJsonNewPassword(),
    );
    return AuthResponse.fromJson(response.data);
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///friends api curd
  ///
  Future<AddFriendResponse> addFriend(AddFriendBody body) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: EndPoints.addFriend,
      data: body.toJson(),
    );
    return AddFriendResponse.fromJson(response.data);
  }

  Future<ApprovalResponse> acceptFriendRequest(
      AcceptFriendRequestBody body) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: EndPoints.acceptRequest,
      data: body.toJson(),
    );
    return ApprovalResponse.fromJson(response.data);
  }

  Future<ApprovalResponse> rejectFriendRequest(RejectBody body) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: EndPoints.rejectRequest,
      data: body.toJson(),
    );
    return ApprovalResponse.fromJson(response.data);
  }

  Future<AddFriendBody> cancelFriendRequest(AddFriendBody body) async {
    final dynamic response = await _apiServices.post(
      endPoint: EndPoints.cancelRequest,
      data: body.toJson(),
    );
    return response;
  }

  Future<UnfriendResponse> unFriendUser(int id) async {
    final RequestResponse response = await _apiServices.delete(
      endPoint: "${EndPoints.unFriendUser}/$id",
    );
    return UnfriendResponse.fromJson(response.data);
  }

  Future<FriendsResponse> getFriends() async {
    final RequestResponse response =
        await _apiServices.get(endPoint: EndPoints.friendsData);
    return FriendsResponse.fromJson(response.data);
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///post apis' crud
  Future<InviteResponse> createNewPost(PostBody? body) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: EndPoints.createPost,
      data: body?.toJson(),
    );
    if (response.success) {
      _profileRep.getProfile();
    }
    return InviteResponse.fromJson(response.data);
  }

  Future<PostResponse> getAllPosts(int page, String filter, String postType,
      String sort, String? radius, Map<String, dynamic>? location,
      {bool isArchived = false}) async {
    Map<String, dynamic> queryParams = {
      'page': page,
      'filter': filter,
      'postType': postType,
      'sort': sort,
      'isArchived': isArchived,
    };

    // Only add radius if it's not null and not empty
    if (radius != null && radius.isNotEmpty) {
      queryParams['radius'] = radius;
    }

    if (location != null) {
      queryParams.addAll(location);
    }

    queryParams.removeWhere(
      (key, value) => value == null || value.toString().isEmpty,
    );

    final RequestResponse response = await _apiServices.get(
        endPoint: EndPoints.getPosts, params: queryParams);

    return PostResponse.fromJson(response.data);
  }

  Future<SinglePostResponse> getSinglePost(int id) async {
    final RequestResponse response =
        await _apiServices.get(endPoint: "${EndPoints.getPost}/$id");

    return SinglePostResponse.fromJson(response.data);
  }

  Future<dynamic> updatePost(int id, PostBody body) async {
    final RequestResponse response = await _apiServices.put(
      endPoint: "${EndPoints.updatePost}/$id",
      data: body.toJson(),
    );
    if (response.success) {
      _profileRep.getProfile();
    }
    return response.data;
  }

  Future<RequestResponse> deletePost(int id) async {
    final RequestResponse response = await _apiServices.delete(
      endPoint: "${EndPoints.deletePost}/$id",
    );
    if (response.success) {
      _profileRep.getProfile();
    }
    return response;
  }

  Future<dynamic> reportPost(int id, String msg) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: "${EndPoints.reportPost}/$id",
      data: {"reason": msg},
    );
    return response.data;
  }

  Future<RequestResponse> blockPost(int id) async {
    final RequestResponse response =
        await _apiServices.post(endPoint: "${EndPoints.blockPost}/$id");
    if (response.success) {
      _profileRep.getProfile();
    }
    return response;
  }

  Future<PostResponseList> getPostResponse(int id) async {
    final RequestResponse response =
        await _apiServices.get(endPoint: "${EndPoints.postsResponse}/$id");
    return PostResponseList.fromJson(response.data);
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///post type apis crud
  ///

  Future<PostTypeResponse> getPostType() async {
    final RequestResponse response = await _apiServices.get(
      endPoint: EndPoints.postType,
    );
    return PostTypeResponse.fromJson(response.data);
  }

  //get Posttype for Feed Filters
  Future<PostTypeResponse> getFeedPostType() async {
    final RequestResponse response = await _apiServices.get(
      endPoint: EndPoints.feedPostType,
    );
    return PostTypeResponse.fromJson(response.data);
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///post visibility api's crud
  ///
  Future<PostVisibilityResponse> getPostVisibilityOption() async {
    final RequestResponse response =
        await _apiServices.get(endPoint: EndPoints.postVisibility);
    return PostVisibilityResponse.fromJson(response.data);
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///search
  Future<SearchResponse> searchUser(String query) async {
    final RequestResponse response = await _apiServices.get(
      endPoint: "${EndPoints.searchData}?$query",
    );
    return SearchResponse.fromJson(response.data);
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///conversation api's crud
  ///
  Future<ConversationCreatedResponse> createConversation(targetId) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: '${EndPoints.conversation}/$targetId',
    );
    return ConversationCreatedResponse.fromJson(response.data);
  }

  //delete conversation
  Future<RequestResponse> deleteConversation(int id, int? messageId) async {
    RequestResponse response = await _apiServices.delete(
      endPoint:
          //  message_id == null
          //     ? EndPoints.conversation + "/$id"
          //     :
          "${EndPoints.conversation}/$id/${messageId ?? 0}",
    );
    return response;
  }

  //search conversation
  Future<dynamic> searchConversation(int userId) async {
    final response = await _apiServices.delete(
      endPoint: "${EndPoints.conversation}/$userId",
    );
    return response;
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///get message of particular user
  ///
  Future<ChatResponse> getMessage(int targetId, int index) async {
    final RequestResponse response = await _apiServices.get(
      // ignore: prefer_interpolation_to_compose_strings
      endPoint: EndPoints.messages + '/$targetId' + "?page=$index",
    );
    return ChatResponse.fromJson(response.data);
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///upload profile image
  ///
  Future<ProfileUpdateResponse> updateProfileImage(url) async {
    final RequestResponse response = await _apiServices
        .put(endPoint: EndPoints.uploadProfileImage, data: {"image_url": url});
    return ProfileUpdateResponse.fromJson(response.data);
  }

  /////////////////////////////////////////////////////////////////////////////////////

  ///
  ///upload File
  ///
  Future<UploadFileResponse> uploadFileProfilePic(imageUrl,
      {bool isProfilePic = false}) async {
    FormData formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(imageUrl),
    });

    final RequestResponse response = await _apiServices.put(
        endPoint: EndPoints.uploadFileV2, data: formData);
    return UploadFileResponse.fromJson(response.data);
  }

  // report user
  Future<RequestResponse> reportUser(int id, {String? reason}) async {
    final RequestResponse response = await _apiServices.post(
        endPoint: EndPoints.reportUser,
        data: {"reportedUserId": id, "reason": reason});
    return response;
  }

  // feedback
  Future<FeedBackResponse> feedback(String title, int rating) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: EndPoints.feedback,
      data: {"title": title, "rating": rating},
    );
    return FeedBackResponse.fromJson(response.data);
  }

  ///
  ///change password
  Future<UpdatePasswordResponse> updatePassword(
      String oldPassword, String newPassword) async {
    final RequestResponse response = await _apiServices.put(
      endPoint: EndPoints.updatePassword,
      data: {"old_password": oldPassword, "new_password": newPassword},
    );
    return UpdatePasswordResponse.fromJson(response.data);
  }

////////////////////////////////////////////////////////////////////////////////////////////////////
  ///
  /// getNotifications
  Future<NotificationResponse> getNotifications() async {
    final RequestResponse response =
        await _apiServices.get(endPoint: EndPoints.notifications);
    return NotificationResponse.fromJson(response.data);
  }

  ///
  /// delete Notification
  Future<dynamic> deleteNotification(int id) async {
    final RequestResponse response =
        await _apiServices.delete(endPoint: "${EndPoints.notifications}/$id");
    return response.data;
  }

  ///
  /// delete all Notifications
  Future<dynamic> deleteAllNotifications() async {
    final RequestResponse response =
        await _apiServices.delete(endPoint: EndPoints.notifications);
    return response.data;
  }

////////////////////////////////////////////////////////////////////////////////

  ///
  ///bestFriend
  Future<BestFriendResponse> bestFriend(int id) async {
    final RequestResponse response =
        await _apiServices.put(endPoint: "${EndPoints.bestFriend}/$id");
    return BestFriendResponse.fromJson(response.data);
  }

  ///
  ///get nearby friends
  Future<NearbyFriendsResponse> getNearbyFriends(LatLng? position,
      String radius, String filters, Map<String, dynamic>? location) async {
    Map<String, dynamic> queryParams = {
      "filter": filters,
      'radius': radius,
    };

    // Only add location parameters if position is provided or location search is specified
    if (position != null || location != null) {
      queryParams["latitude"] = position?.latitude ?? 38.904214;
      queryParams["longitude"] = position?.longitude ?? -77.015926;

      if (location != null) {
        queryParams.addAll(location);
      }
    }

    // Remove empty parameters
    queryParams
        .removeWhere((key, value) => value == null || value.toString().isEmpty);

    final response = await _apiServices.get(
        endPoint: EndPoints.nearbyFriendsAndEvents, params: queryParams);

    return NearbyFriendsResponse.fromJson(response.data);
  }

  //register phone
  Future<RegisterPhoneResponse> registerPhone(
      int id, String phone, String userName) async {
    RequestResponse response = await _apiServices.put(
        endPoint: EndPoints.registerPhone,
        data: {"userId": id, "phoneNumber": phone, "user_name": userName});
    log.w("response in database ${response.toJson()}");
    return RegisterPhoneResponse.fromJson(response.data);
  }

  //update profile
  Future<UpdateProfileResponse> updateProfile(UpdateProfileBody body) async {
    RequestResponse response = await _apiServices.put(
        endPoint: EndPoints.updateProfile, data: body.toJson());
    if (response.success) {
      // locator<AuthService>().getUserProfile();
    }

    return UpdateProfileResponse.fromJson(response.data);
  }

  //update notification status
  Future<dynamic> updateNotificationStatus(bool status) async {
    RequestResponse response = await _apiServices.post(
        endPoint: EndPoints.notificationStatus,
        data: {"is_notification_on": status});
    return response;
  }

  //update profile visibility status
  Future<dynamic> updateProfileVisibility(
      SettingsCommonModel visibilityObj) async {
    RequestResponse response =
        await _apiServices.post(endPoint: EndPoints.profileVisibility, data: {
      "public": visibilityObj.public,
      "friend": visibilityObj.friend,
      "friendOfFriend": visibilityObj.friendOfFriend
    });
    return response;
  }

  //update message privacy
  Future<dynamic> updateMessagePrivacy(SettingsCommonModel privacyObj) async {
    RequestResponse response = await _apiServices.post(
      endPoint: EndPoints.messagePrivacy,
      data: {
        "public": privacyObj.public,
        "friend": privacyObj.friend,
        "friendOfFriend": privacyObj.friendOfFriend
      },
    );
    return response;
  }

  //get notification status
  Future<NotificationStatusResponse> getNotificationStatus() async {
    RequestResponse response = await _apiServices.get(
      endPoint: EndPoints.getNotificationStatus,
    );
    return NotificationStatusResponse.fromJson(response.data);
  }

  //get profile visibility status
  Future<ProfileVisibility> getProfileVisibilityStatus() async {
    RequestResponse response =
        await _apiServices.get(endPoint: EndPoints.profileVisibility);
    return ProfileVisibility.fromJson(response.data['body']);
  }

  //get message privacy
  Future<MessagePrivacy> getMessagePrivacy() async {
    RequestResponse response =
        await _apiServices.get(endPoint: EndPoints.messagePrivacy);
    return MessagePrivacy.fromJson(response.data['body']);
  }

  //get other user profile data
  Future<FriendsUserProfileResponse> getOtherUserProfile(int id) async {
    final response =
        await _apiServices.get(endPoint: "${EndPoints.otherUserProfile}/$id");
    return FriendsUserProfileResponse.fromJson(response.data);
  }

  ///delete account
  Future<UserProfileResponse> deleteAccount() async {
    RequestResponse response =
        await _apiServices.delete(endPoint: EndPoints.userProfile);

    return UserProfileResponse.fromJson(response.data);
  }

  ///delete home town
  Future<UserProfileResponse> deleteHomeTown(int id) async {
    RequestResponse response =
        await _apiServices.delete(endPoint: "${EndPoints.homeTown}/$id");

    return UserProfileResponse.fromJson(response.data);
  }

  ///delete work
  Future<dynamic> deleteWork(int id) async {
    RequestResponse response =
        await _apiServices.delete(endPoint: "${EndPoints.work}/$id");

    return response.data;
  }

  ///delete school
  Future<dynamic> deleteSchool(int id) async {
    RequestResponse response =
        await _apiServices.delete(endPoint: "${EndPoints.schools}/$id");

    return response.data;
  }

  ///update place
  Future<dynamic> updatePlace(Map<String, dynamic> body) async {
    RequestResponse response = await _apiServices.put(
      endPoint: EndPoints.updateCreate,
      data: body,
    );

    return response.data;
  }

  ///update lives in
  Future<UserProfileResponse> updateLivesIn(Map<String, dynamic> body) async {
    RequestResponse response = await _apiServices.put(
      endPoint: EndPoints.updateLivesIn,
      data: body,
    );

    return UserProfileResponse.fromJson(response.data);
  }

///////////////////////////////
  ///VERSION 2.0
//////////////////////////////
  ///
  ///add new city
  Future<UserProfileResponse> addNewCity(String newCity,
      {bool? isLiveIn}) async {
    RequestResponse response = await _apiServices.post(
        endPoint: EndPoints.hometown,
        data: {"city_name": newCity, "is_live_in": isLiveIn});

    return UserProfileResponse.fromJson(response.data);
  }

  ///update old city
  Future<UserProfileResponse> updateCity(String title, int id) async {
    RequestResponse response = await _apiServices.put(
        endPoint: EndPoints.hometown, data: {"city_name": title, "id": id});

    return UserProfileResponse.fromJson(response.data);
  }

  ///update personal data
  Future<UpdateProfileResponse> updatePersonalData(
      UpdateProfileBody body) async {
    RequestResponse response = await _apiServices.put(
        endPoint: EndPoints.profileData, data: body.toJsonPersonalDataUpdate());

    return UpdateProfileResponse.fromJson(response.data);
  }

  ///update about me
  Future<UserProfileResponse> updateUserBio(String aboutMe) async {
    RequestResponse response = await _apiServices
        .put(endPoint: EndPoints.bio, data: {"about_me": aboutMe});

    return UserProfileResponse.fromJson(response.data);
  }

  ///add user information
  Future<UserInfoResponse> addUserInformation(
      SignUpBody body, File? imageFile) async {
    FormData formData = FormData.fromMap({
      'file': imageFile != null
          ? await MultipartFile.fromFile(imageFile.path)
          : null,
      "fk_gender_id": body.genderId,
      "date_of_birth": body.dob,
      "city_name": body.hometown,
      "works": (body.work?.company == "" && body.work?.job == "")
          ? null
          : body.work?.toJson(),
      "schools": (body.school?.degree == "" && body.school?.school == "")
          ? null
          : body.school?.toJson(),
      "about_me": body.aboutMe,
    });

    final RequestResponse response = await _apiServices.post(
      endPoint: EndPoints.info,
      data: imageFile != null ? formData : body.toJsonUserInfo(),
    );
    return UserInfoResponse.fromJson(response.data);
  }

  ////
  ///SCHOOL
  Future<UserProfileResponse> deleteMySchool(int id) async {
    RequestResponse response =
        await _apiServices.delete(endPoint: "${EndPoints.mySchool}/$id");

    return UserProfileResponse.fromJson(response.data);
  }

  Future<UserProfileResponse> updateSchool(int id, UserSchool school) async {
    RequestResponse response = await _apiServices.put(
        endPoint: EndPoints.mySchool,
        data:
            // school.toJson()
            {
          "school_id": id,
          "school_name": school.school,
          "degree": school.degree
        });

    return UserProfileResponse.fromJson(response.data);
  }

  Future<UserProfileResponse> addSchool(UserSchool school) async {
    RequestResponse response = await _apiServices.post(
        endPoint: EndPoints.mySchool,
        data: {"school_name": school.school, "degree": school.degree});

    return UserProfileResponse.fromJson(response.data);
  }

  ////
  ///WORK
  Future<UserProfileResponse> addMyWork(UserWork work) async {
    RequestResponse response = await _apiServices.post(
        endPoint: EndPoints.myWork,
        data: {"job": work.job, "company": work.company});

    return UserProfileResponse.fromJson(response.data);
  }

  Future<UserProfileResponse> updateMyWork(int id, UserWork work) async {
    RequestResponse response = await _apiServices.put(
        endPoint: EndPoints.myWork,
        data: {"job": work.job, "company": work.company, "work_id": id});

    return UserProfileResponse.fromJson(response.data);
  }

  Future<UserProfileResponse> deleteMyWork(int id) async {
    RequestResponse response = await _apiServices.delete(
      endPoint: "${EndPoints.myWork}/$id",
    );

    return UserProfileResponse.fromJson(response.data);
  }

  Future<UserProfileResponse> updateInterests(List<int> ids) async {
    RequestResponse response = await _apiServices.put(
      endPoint: EndPoints.interests,
      data: {"interest_id": ids},
    );

    return UserProfileResponse.fromJson(response.data);
  }

  ///
/////////////////GROUP CHAT///////////////
  ///
  ///get users when creating new conversation
  Future<dynamic> getUsersForNewConversation() async {
    final RequestResponse response = await _apiServices.get(
        endPoint: "EndPoints.getUsersForNewConversation");
    return response.data;
  }

  ///create group
  Future<CreateGroupResponse> createGroupChat(String groupName,
      String description, File? profile, List<int> userIds, int? postId) async {
    String userIdList = userIds.toString();
    FormData formData = FormData.fromMap({
      'file': profile != null ? await MultipartFile.fromFile(profile.path) : '',
      "group_name": groupName,
      "description": description,
      "userIds": userIdList,
    });

    if (postId != null) {
      formData.fields.add(MapEntry('fk_post_id', postId.toString()));
    }
    final RequestResponse response = await _apiServices.post(
        endPoint: EndPoints.createGroup, data: formData);
    return CreateGroupResponse.fromJson(response.data);
  }

  ///create group
  Future<UpdateGroupResponse> updateGroupDetails(
      String groupName, String description, File? profile, int groupId) async {
    FormData formData = FormData.fromMap({
      'file': profile != null ? await MultipartFile.fromFile(profile.path) : '',
      "group_name": groupName,
      "description": description,
      "group_id": groupId
    });
    final RequestResponse response =
        await _apiServices.put(endPoint: EndPoints.updateGroup, data: formData);

    return UpdateGroupResponse.fromJson(response.data);
  }

  ///delete group
  Future<RequestResponse> deleteGroup(int groupId) async {
    final RequestResponse response = await _apiServices.delete(
      endPoint: "${EndPoints.deleteGroup}/$groupId",
    );
    return response;
  }

  ///add memebers in the group
  Future<RequestResponse> addMembersToGroup(int groupId, List<int> userId,
      {bool isResponse = false}) async {
    final RequestResponse response = await _apiServices.post(
        endPoint: EndPoints.addMember,
        data: {
          "group_id": groupId,
          "user_id": userId,
          'is_response': isResponse
        });
    return response;
  }

  ///remove members
  Future<RequestResponse> removeMembersFromGroup(
      int groupId, int userId) async {
    final RequestResponse response = await _apiServices.delete(
      endPoint: "${EndPoints.removeMember}/$groupId/[$userId]",
      //     data: {
      //   "group_id": groupId,
      //   "user_id": userId,
      // }
    );
    return response;
  }

  ///get messages of a group
  Future<GroupChatResponse> getMessagesFromSpecificGroup(
      int groupId, int page) async {
    final RequestResponse response = await _apiServices.get(
      endPoint: "${EndPoints.groupMessages}/$groupId",
    );
    return GroupChatResponse.fromJson(response.data);
  }

  ///get group info
  Future<GroupInfoResponse> getGroupInfo(int groupId) async {
    final RequestResponse response =
        await _apiServices.get(endPoint: "${EndPoints.groupInfo}/$groupId");
    return GroupInfoResponse.fromJson(response.data);
  }

  ///get user groups
  Future<GroupChatsResponse> getUserGroups() async {
    final RequestResponse response =
        await _apiServices.get(endPoint: EndPoints.userGroups);
    return GroupChatsResponse.fromJson(response.data);
  }

  ///leave group
  Future<RequestResponse> leaveGroup(int groupId) async {
    final RequestResponse response =
        await _apiServices.delete(endPoint: "${EndPoints.leaveGroup}/$groupId");
    return response;
  }

////////////////////////////////////////////////////////////
////// FOF
///////////////////////////////////////////////////

  ///get friends && fof
  Future<FriendsWithFofResponse> getFriendsAndFof() async {
    final RequestResponse response =
        await _apiServices.get(endPoint: EndPoints.friendWithFof);
    return FriendsWithFofResponse.fromJson(response.data);
  }

  ///get friends && fof
  Future<FriendWithFriendsOfFriendsForGroupResponse>
      getFriendsAndFofForGroup() async {
    final RequestResponse response =
        await _apiServices.get(endPoint: EndPoints.friendWithFofGroup);
    return FriendWithFriendsOfFriendsForGroupResponse.fromJson(response.data);
  }

  ///
  ///upload File
  ///
  Future<UploadFileResponse> uploadFile(imageUrl) async {
    FormData formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(imageUrl),
    });

    final RequestResponse response =
        await _apiServices.put(endPoint: EndPoints.uploadFile, data: formData);
    return UploadFileResponse.fromJson(response.data);
  }

  ///settings location update
  Future<RequestResponse> updateLocationSettings(
      SettingsCommonModel body) async {
    final RequestResponse response = await _apiServices
        .put(endPoint: EndPoints.updateLocationSettings, data: {
      "friendOfFriend": body.friendOfFriend,
      "friend": body.friend,
    });
    return response;
  }

  Future<RequestResponse> getLocationSettings() async {
    final RequestResponse response =
        await _apiServices.get(endPoint: EndPoints.getLocationSettings);
    return response;
  }

  Future<DistanceUnitResponse> getUnitSettings() async {
    final RequestResponse response =
        await _apiServices.get(endPoint: EndPoints.distanceUnitSetting);
    return DistanceUnitResponse.fromJson(response.data);
  }

  Future<RequestResponse> updateDistanceUnit(
      SettingsCommonModel unitObject) async {
    final RequestResponse response = await _apiServices.put(
        endPoint: EndPoints.distanceUnitSetting,
        data: {"unit": unitObject.unit});

    return response;
  }

  //archive conversation
  Future<RequestResponse> archiveChat(int id) async {
    final RequestResponse response =
        await _apiServices.put(endPoint: "${EndPoints.archiveChat}/$id");
    return response;
  }

  //get archive conversations
  Future<ArchivedChatResponse> getConversations(
      bool isArchieve, ConversationType type, int page, String search) async {
    final RequestResponse response = await _apiServices.get(
        endPoint: EndPoints.archivedConversations,
        params: {
          'is_archived': isArchieve,
          "filter": type.name,
          "page": page,
          'search': search
        });
    return ArchivedChatResponse.fromJson(response.data);
  }

  // archive posts
  Future<RequestResponse> archivePost(int id) async {
    final RequestResponse response =
        await _apiServices.put(endPoint: "${EndPoints.archivePost}/$id");
    if (response.success) {
      _profileRep.getProfile();
    }
    return response;
  }

  Future<ArchivePostResponse> getArchivedPosts() async {
    final RequestResponse response = await _apiServices.get(
      endPoint: EndPoints.archivePost,
    );
    return ArchivePostResponse.fromJson(response.data);
  }

  Future<SettingsResponseModel> getProfileSettings() async {
    final RequestResponse response = await _apiServices.get(
      endPoint: EndPoints.settings,
    );
    return SettingsResponseModel.fromJson(response.data);
  }

  // Event interest
  Future<RequestResponse> toggleEvent(int id) async {
    final RequestResponse response = await _apiServices
        .put(endPoint: EndPoints.toggleEvent, params: {'id': id});
    return RequestResponse.fromJson(response.data);
  }

  // Event Reach
  Future<RequestResponse> eventReach(int id) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: "${EndPoints.eventReach}?id= $id",
    );
    return response;
  }

  // Mark event as not interested
  Future<MarkEventNotInterestedResponse> markEventNotInterested(
      int eventId, String reason) async {
    final RequestResponse response = await _apiServices.post(
      endPoint: "${EndPoints.markEventNotInterested}/$eventId/not-interested",
      data: MarkEventNotInterestedRequest(reason: reason).toJson(),
    );
    return MarkEventNotInterestedResponse.fromJson(response.data);
  }

  // Get user event preferences
  Future<EventPreferencesResponse> getEventPreferences() async {
    final RequestResponse response = await _apiServices.get(
      endPoint: EndPoints.getEventPreferences,
    );
    return EventPreferencesResponse.fromJson(response.data);
  }

  ///get friends && fof with groups
  Future<FriendWithFriendsOfFriendsForGroupResponse> getUsersAndGroups() async {
    final RequestResponse response =
        await _apiServices.get(endPoint: EndPoints.usersAndGroups);
    return FriendWithFriendsOfFriendsForGroupResponse.fromJson(response.data);
  }
}
