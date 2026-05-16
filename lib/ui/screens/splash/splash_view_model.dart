import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:noca/core/extensions/bool.extension.core.dart';
import 'package:noca/core/others/base_view_model.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/core/repo/feed_repository/feed_repository.dart';
import 'package:noca/core/repo/friends_repository/friends_repository.dart';
import 'package:noca/core/repo/map_repository/map_repository.dart';
import 'package:noca/core/routes/router.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/local_storage_service.dart';
import 'package:noca/core/services/notifications_service.dart';
import 'package:noca/core/services/version_update_service.dart';
import 'package:noca/locator.dart';

class SplashViewModel extends BaseViewModel {
  ///log
  final log = CustomLogger(className: 'SplashViewModel');

  /// Flag to prevent splash logic from running multiple times across hot restarts
  static bool _hasInitialized = false;

  /// Instance level flag to prevents multiple navigation calls from this instance
  bool _isNavigated = false;

  ///services
  final _authService = locator<AuthService>();
  final _localStorageService = locator<LocalStorageService>();
  final _notificationService = locator<NotificationsService>();

  ///database realtime
  String maintenanceMessage = "";
  DatabaseReference isUnderMaintenance =
      FirebaseDatabase.instance.ref('is_under_maintenance');
  DatabaseReference maintenanceMoodMessage =
      FirebaseDatabase.instance.ref('under_maintenance_message');

  ///animation
  double containerOpacity = 0.4;
  AnimationController? _controller;
  Duration animationDuration = const Duration(milliseconds: 200);

  ///context
  late BuildContext context;

  ///key
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  ///constructor
  SplashViewModel(TickerProvider tickerProvider, this.context) {
    _init(tickerProvider);
  }

  ///init
  void _init(TickerProvider tickerProvider) {
    final startTime = DateTime.now();
    print('⏱️ SPLASH START: ${startTime.millisecondsSinceEpoch}');

    _animateController(tickerProvider);
    _checkMaintenanceMood();
    _initialAppSetup();

    final endTime = DateTime.now();
    final duration = endTime.difference(startTime).inMilliseconds;
    print('⏱️ SPLASH INIT COMPLETED: ${duration}ms');
  }

  ///control animator
  void _animateController(TickerProvider tickerProvider) {
    _controller = AnimationController(
        vsync: tickerProvider, duration: const Duration(milliseconds: 400));
    _controller?.forward();
    containerOpacity = 1;
    notifyListeners();
  }

  ///
  ///maintenance mood
  void _checkMaintenanceMood() async {
    try {
      final event = await maintenanceMoodMessage.once();
      maintenanceMessage = event.snapshot.value.toString();
      _listenMaintenanceMood(event);
    } catch (e, s) {
      log.e("@_checkMaintenanceMood exception $e");
      log.e(s);
    }
    notifyListeners();
  }

  ///listener for maintenance mood
  void _listenMaintenanceMood(DatabaseEvent event) {
    try {
      isUnderMaintenance.onValue.listen((event) {
        log.d(event.snapshot.value);
        if (event.snapshot.value == true) {
          GoRouter.of(context).go(AppRoutes.errorHandlePath);
        } else {
          // Only call _initialAppSetup if not already initialized
          if (!_hasInitialized) {
            _initialAppSetup();
          }
        }
      });
    } catch (e) {
      log.e(e);
      // Only call _initialAppSetup if not already initialized
      if (!_hasInitialized) {
        _initialAppSetup();
      }
    }
  }

  Future<bool> _canProceed() async {
    // First, init local storage to check for saved token
    await _localStorageService.init();

    // Check if user has a saved token (was logged in before)
    String? savedToken = _localStorageService.accessToken;
    bool hasToken = savedToken != null && savedToken.isNotEmpty;

    log.d('hasToken: $hasToken');

    if (hasToken) {
      log.d('User has token - proceeding to Feed immediately');
      return true;
    }

    bool isDeviceConnected = await _checkDeviceConnection();
    if (!isDeviceConnected) {
      log.d(
          'No internet but allowing navigation - feed will show no-internet widget');
    }

    return true;
  }

  Future<bool> _checkDeviceConnection() async {
    return await InternetConnectionChecker.createInstance().hasConnection;
  }

  ///initial setup
  void _initialAppSetup() async {
    final setupStartTime = DateTime.now();
    print(
        '🔍 SplashViewModel - _initialAppSetup called, _hasInitialized: $_hasInitialized');

    // Prevent running multiple times
    if (_hasInitialized) {
      print('🔍 SplashViewModel - Already initialized, skipping setup');
      return;
    }

    if (await _canProceed()) {
      _authService.doSetup(context);

      // CRITICAL: Pre-initialize FeedRepository to open Hive box
      // This enables instant sync cache loading when FeedViewModel is created
      print('🔍 SplashViewModel - Pre-initializing FeedRepository...');
      final feedRepo = locator<FeedRepository>();
      await feedRepo.ensureInitialized();
      print('🔍 SplashViewModel - FeedRepository initialized');

      // Pre-initialize FriendsRepository for instant loading
      print('🔍 SplashViewModel - Pre-initializing FriendsRepository...');
      final friendsRepo = locator<FriendsRepository>();
      await friendsRepo.ensureInitialized();
      print('🔍 SplashViewModel - FriendsRepository initialized');

      // initialize MapRepository for instant loading
      print('🔍 SplashViewModel - Pre-initializing MapRepository...');
      final mapRepo = locator<MapRepository>();
      await mapRepo.ensureInitialized();
      print('🔍 SplashViewModel - MapRepository initialized');

      final elapsedTime =
          DateTime.now().difference(setupStartTime).inMilliseconds;
      final minimumDisplayTime = 800;
      final remainingTime = minimumDisplayTime - elapsedTime;

      if (remainingTime > 0) {
        print(
            '🔍 SplashViewModel - Waiting ${remainingTime}ms for animation to complete');
        await Future.delayed(Duration(milliseconds: remainingTime));
      }

      _initialRoute();
      _hasInitialized = true;

      // Background initialization
      _deferredInitialization();

      print('🔍 SplashViewModel - Setup completed, marked as initialized');
      notifyListeners();
    }
  }

  /// Background initialization that happens AFTER navigation
  void _deferredInitialization() async {
    print(
        '🔍 SplashViewModel - Starting deferred initialization in background');

    try {
      // Heavy auth operations (profile fetch, FCM token, settings)
      await _authService.doFullSetup(context);

      // Notification initialization
      await _notificationService.initConfigure();

      // Only check version if online
      bool isOnline = await _checkDeviceConnection();
      if (isOnline) {
        // This might show a dialog, but user is already in the app
        VersionUpdateService().checkForUpdate(context);
      }

      print('🔍 SplashViewModel - Deferred initialization completed');
    } catch (e) {
      log.e('Error in deferred initialization: $e');
    }
  }

  // ///get country name
  // Future<String> getCountryName() async {
  //   Position position = await Geolocator.getCurrentPosition(
  //       desiredAccuracy: LocationAccuracy.high);
  //   debugPrint('location: ${position.latitude}');
  //   final coordinates = Coordinates(position.latitude, position.longitude);
  //   var addresses =
  //       await Geocoder.local.findAddressesFromCoordinates(coordinates);
  //   var first = addresses.first;
  //   return first.countryName; // this will return country name
  // }

  ///initial route
  Future<void> _initialRoute() async {
    print(
        '🔍 SplashViewModel - _initialRoute called, _isNavigated: $_isNavigated');

    if (_isNavigated) {
      print(
          '🔍 SplashViewModel - Navigation already triggered, skipping route logic');
      return;
    }

    print('🔍 SplashViewModel - _alreadyLogin: ${_alreadyLogin()}');
    print('🔍 SplashViewModel - _isProfileExist: ${_isProfileExist()}');
    print('🔍 SplashViewModel - _phoneNotRegister: ${_phoneNotRegister()}');
    print('🔍 SplashViewModel - _otpVerification: ${_otpVerification()}');

    // CHECK 1: If user is already logged in (has token) → Go to Feed
    if (_alreadyLogin()) {
      print('🔍 SplashViewModel - Routing to feed (already logged in)');
      _routeTo(AppRoutes.feedPath);
      return;
    }

    // CHECK 2: No profile exists → Go to welcome
    if (!_isProfileExist()) {
      print('🔍 SplashViewModel - Routing to welcome (no profile)');
      _routeTo(AppRoutes.welcomePath);
    }

    // CHECK 3: Phone not registered
    else if (_phoneNotRegister()) {
      print('🔍 SplashViewModel - Routing to regPhone (phone not registered)');
      GoRouter.of(getContext!).go(AppRoutes.regPhonePath,
          extra: {"userId": _authService.userProfile?.id});
    }

    // CHECK 4: OTP not verified
    else if (!_otpVerification()) {
      print('🔍 SplashViewModel - Routing to OTP (OTP not verified)');
      GoRouter.of(getContext!).go(AppRoutes.otpPath, extra: {
        "phone": _authService.userProfile?.mobile,
        "id": _authService.userProfile?.id,
        'isPhoneUpdate': false,
        'phone_id': 0,
      });
    }

    // Fallback
    else {
      print('🔍 SplashViewModel - Routing to welcome (fallback)');
      _routeTo(AppRoutes.welcomePath);
    }
  }

  ///profile check
  bool _isProfileExist() {
    return _authService.userProfile?.id == null ? false : true;
  }

  ///phone check
  bool _phoneNotRegister() {
    return _authService.userProfile?.mobile == null ? true : false;
  }

  /// otp check
  bool _otpVerification() {
    return _authService.userProfile?.isPhoneVerified.isTrue ?? false;
  }

  ///login check
  bool _alreadyLogin() {
    log.d("@already Logged in");
    log.d(_authService.isLogin);
    return _authService.isLogin;
  }

  ///route
  void _routeTo(String path) {
    print('🔍 SplashViewModel - _routeTo called with path: $path');
    print(
        '⏱️ NAVIGATING TO: $path at ${DateTime.now().millisecondsSinceEpoch}');

    // Prevent multiple navigation calls using instance flag
    if (_isNavigated) {
      print(
          '🔍 SplashViewModel - Navigation already in progress, skipping navigation to: $path');
      return;
    }

    _isNavigated = true;

    SchedulerBinding.instance.addPostFrameCallback((_) {
      print('🔍 SplashViewModel - Executing navigation to: $path');
      GoRouter.of(getContext!).go(path);
      print('🔍 SplashViewModel - Navigation to $path completed');
      print(
          '⏱️ NAVIGATION COMPLETED at ${DateTime.now().millisecondsSinceEpoch}');

      // Mark as completed after successful navigation
      markAsCompleted();
    });
  }

  /// Reset initialization flag (for logout scenarios)
  static void resetInitialization() {
    _hasInitialized = false;
    print('🔍 SplashViewModel - Initialization flag reset');
  }

  /// Mark as completed when user navigates away
  void markAsCompleted() {
    _hasInitialized = true;
    print(
        '🔍 SplashViewModel - Marked as completed, will not interfere with navigation');
  }

  ///dispose
  @override
  void dispose() {
    _controller?.dispose();
    // Mark as completed to prevent further interference
    _hasInitialized = true;
    print('🔍 SplashViewModel - Disposed, marked as completed');
    super.dispose();
  }
}
