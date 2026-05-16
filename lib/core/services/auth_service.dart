import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:noca/core/enums/otp_type.dart';
import 'package:noca/core/models/body/reset_password_body.dart';
import 'package:noca/core/models/body/signup_body.dart';
import 'package:noca/core/models/body/update_profile_body.dart';
import 'package:noca/core/models/responses/base_responses/request_response.dart';
import 'package:noca/core/models/responses/login_response.dart';
import 'package:noca/core/models/other_models/apple_auth_object_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/responses/apple_login_response.dart';
import 'package:noca/core/models/responses/auth_response.dart';
import 'package:noca/core/models/responses/login_google_response.dart';
import 'package:noca/core/models/responses/otp_response.dart';
import 'package:noca/core/models/responses/profile_settings_response.dart';
import 'package:noca/core/models/responses/reset_password_response.dart';
import 'package:noca/core/models/responses/sign_up_response.dart';
import 'package:noca/core/models/responses/update_profile_response.dart';
import 'package:noca/core/models/responses/user_profile_response.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/device_info_service.dart';
import 'package:noca/core/services/local_storage_service.dart';
import 'package:noca/core/services/notifications_service.dart';
import 'package:noca/core/repo/profile_repository/profile_repository.dart';
import 'package:noca/locator.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// [signupWithEmailAndPassword]: This method is used for signup with email and password.
///
/// [signupWithApple]:
///
/// [signupWithGmail]:
///
/// [signupWithFacebook]:
///
/// [logout]:
///

//T0d0: Fix linter issues (camelCase and spellings)
class AuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  bool isLogin = false;
  final _localStorageService = locator<LocalStorageService>();
  final _dbService = locator<DatabaseService>();
  ProfileRepository get _profileRepo => locator<ProfileRepository>();

  /// Quick access to cached user profile (read-only)
  /// For full profile management, use ProfileRepository in ViewModels
  User? get userProfile {
    final cachedProfile = _profileRepo.getCachedProfileSync();
    return cachedProfile?.data;
  }

  SettingsCommonModel? distanceUnit;

  String countryCode = "US";
  SignUpBody signUpBody = SignUpBody();
  static final log = CustomLogger(className: 'AuthService');

  ///data object
  // data();
  AuthService() {
    ///get data from dashboard
    ///convert data to that model (object)
    // data.setdata(languageCode):
  }

  getUserSettings() async {
    SettingsResponseModel response = await _dbService.getProfileSettings();
    distanceUnit = response.body?.distanceUnit;
  }

  ///setup
  doSetup(context) {
    print('🔍 AuthService - doSetup called (FAST VERSION)');
    isLogin = _checkLogin();
    print('🔍 AuthService - isLogin: $isLogin');
    print('🔍 AuthService - doSetup completed (INSTANT)');
  }

  /// fetches profile, settings, updates tokens
  doFullSetup(context) async {
    print('🔍 AuthService - doFullSetup called (BACKGROUND)');
    if (isLogin) {
      print(
          '🔍 AuthService - User is logged in, refreshing profile and settings in background');
      await _updateFcmToken();
      await getUserSettings();
      print('🔍 AuthService - doFullSetup completed');
    } else {
      print('🔍 AuthService - User is not logged-in');
    }
  }

  /// Updating FCM Token here...
  _updateFcmToken() async {
    final fcmToken = await _getFcmToken();
    final deviceId = await _getDeviceId();
    if (fcmToken == null) return;
    final response = await _dbService.updateFcmToken(deviceId, fcmToken);
    if (response != null) {
      if (response.success) {
        log.d('FCM token updated successfully');
      }
    }
  }

  ///get fcm token
  _getFcmToken() async {
    return await locator<NotificationsService>().getFcmToken();
  }

  ///get device id
  _getDeviceId() async {
    return await DeviceInfoService().getDeviceId();
  }

  ///check if user is logged in
  _checkLogin() {
    final hasToken = _localStorageService.accessToken != null;
    print('🔍 AuthService - _checkLogin: accessToken exists: $hasToken');
    return hasToken;
  }

  ///get local country code
  // _getCountryCode(BuildContext context) async {
  //   try {
  //     return await _locationService.getIsoCountryCode(context);
  //   } catch (e) {
  //     log.e("exception in _getCountryCode $e");
  //     return '';
  //   }
  // }

  ///sign up phone and password
  Future<SignUpRes> signupWithEmailAndPassword(SignUpBody body) async {
    late RequestResponse response;
    response = await _dbService.signup(body);

    return SignUpRes.fromJson(response.data);
  }

  ///save access token locally
  _saveAccessTokenLocally(token) {
    _localStorageService.accessToken = token;
  }

  ///reset password
  Future<ResetPasswordRes> resetPassword(ResetPasswordBody body) async {
    final RequestResponse response = await _dbService.resetPassword(body);
    return ResetPasswordRes.fromJson(response.data);
  }

  ///new password
  newPassword(ResetPasswordBody body) async {
    final AuthResponse response = await _dbService.changePassword(body);
    if (response.success) {
      _localStorageService.accessToken = null;
    }
    return response;
  }

  ///login phone && password
  Future<LoginResponse> loginWithPhoneAndPassword(SignUpBody body) async {
    late LoginResponse response;
    response = await _dbService.loginWithPhoneAndPassword(body);
    log.w("in auth service ");
    log.w(response.error);
    if (response.success) {
      _saveAccessTokenLocally(response.body?.accessToken);
      await _updateFcmToken();
    }
    return response;
  }

  /// Google login
  Future<GoogleLoginResponse?> loginWithGoogle() async {
    GoogleLoginResponse? response;

    await _googleSignIn.signOut();
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser != null) {
      SignUpBody signUpBody = getUserDetailsFromGoogle(googleUser);
      response = await _dbService.loginWithGoogle(signUpBody);
      if (response.success) {
        if (response.body?.accessToken != null) {
          await _saveAccessTokenLocally(response.body?.accessToken);
          await _updateFcmToken();
          // await getUserProfile();
        }
      }
    }
    // +923352158088
    // Arsalan@123
    // +923352158088
    // else {
    //   ///user not get
    // }
    return response;
  }

  getUserDetailsFromGoogle(GoogleSignInAccount googleUser) {
    /// manage first last names
    List<String> name = googleUser.displayName!.split(" ");
    String firstName = name.first;
    String lastName = name.last;
    String middleName = name[1];
    if (middleName != firstName && middleName != lastName) {
      firstName = "$firstName $middleName";
    }
    SignUpBody signUpBody = SignUpBody(
      lastName: lastName,
      firstName: firstName,
      imageUrl: googleUser.photoUrl ?? "",
      email: googleUser.email,
    );
    return signUpBody;
  }

  ///
  Future<VerifyOtpResponse> verifyOtp(String otp, OtpType otpType,
      {int? id, bool isPhoneUpdate = false, int? phoneId}) async {
    VerifyOtpResponse response = await _dbService.verifyOtp(otp, otpType,
        id: id, isPhoneUpdate: isPhoneUpdate, phoneId: phoneId);
    if (response.success ?? false) {
      _localStorageService.accessToken = response.body?.token;
      if (otpType == OtpType.verifySignup) {
        _updateFcmToken();
      }
    }
    return response;
  }

  // Returns the sha256 hash of [input] in hex notation.
  String sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  String generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  ///login with apple
  Future<AppleLoginResponse> loginWithApple() async {
    late AppleLoginResponse response;

    final rawNonce = generateNonce();
    final nonce = sha256ofString(rawNonce);

    AppleAuthObject appleAuthObject = AppleAuthObject();

    try {
      final appleCredentials =
          await SignInWithApple.getAppleIDCredential(scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ], nonce: nonce);

      appleAuthObject.authorizationCode = appleCredentials.authorizationCode;

      response = await _dbService.loginWithApple(appleAuthObject);
      if (response.success) {
        await _saveAccessTokenLocally(response.body?.accessToken);
        await _updateFcmToken();
      }
      return response;
    } catch (e) {
      log.e('Exception @loginWithApple: $e');
    }
    return response;
  }

  ///logout
  logout() async {
    String deviceId = await DeviceInfoService().getDeviceId();
    await _dbService.clearFcmToken(deviceId);
    await _googleSignIn.signOut();
    isLogin = false;
    _localStorageService.accessToken = null;
    _localStorageService.setNotificationsCount = 0;
    // Clear profile cache on logout
    await _profileRepo.clearCache();
  }

  ///delete account
  deleteAccount() async {
    UserProfileResponse res = await _dbService.deleteAccount();
    if (res.success) {
      logout();
    }
    return res;
  }

  //update personal data
  Future<UpdateProfileResponse> updatePersonalData(
      UpdateProfileBody body) async {
    UpdateProfileResponse response = await _dbService.updatePersonalData(body);
    if (response.success) {
      if (response.body?.token != null) {
        _localStorageService.accessToken = response.body?.token;
      }
    }

    return response;
  }
}

class Data {
  int? currency;
  int? language;

  setData(languageCode) {
    currency = 1;
  }
}
