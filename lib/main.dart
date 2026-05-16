import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:noca/core/enums/env.dart';
import 'package:noca/core/enums/friend_relation.dart';
import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/models/other_models/friends_model.dart';
import 'package:noca/core/models/other_models/friends_profile_model.dart';
import 'package:noca/core/models/other_models/friends_request_model.dart';
import 'package:noca/core/models/other_models/gender_model.dart';
import 'package:noca/core/models/other_models/interest_model.dart';
import 'package:noca/core/models/other_models/mutual_friend_model.dart';
import 'package:noca/core/models/other_models/nearby_friends_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/models/other_models/user_profile_model.dart';
import 'package:noca/core/models/other_models/user_school_model.dart';
import 'package:noca/core/models/other_models/user_work_model.dart';
import 'package:noca/core/models/responses/post_type_response.dart';
import 'package:noca/core/services/hive_servies.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'app.dart';
import 'core/models/other_models/user_place_model.dart';
import 'core/others/logger_customizations/custom_logger.dart';
import 'locator.dart';

Future<void> main() async {
  await ScreenUtil.ensureScreenSize();
  await Firebase.initializeApp();
  await HiveServices().initializeHive();

  // Register all the adapters
  registerModelAdapters();

  // runZonedGuarded<Future<void>>(() async {
  WidgetsFlutterBinding.ensureInitialized();

  ///disable landscape mood
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Pass all uncaught errors from the framework to Crashlytics.
  FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  VisibilityDetectorController.instance.updateInterval =
      Duration(milliseconds: 100);

  ///locator set environment
  await setupLocator(Env.stage);

  ///run app
  runApp(const MyApp());
  // }, (error, stack) => FirebaseCrashlytics.instance.recordError(error, stack));
}

registerModelAdapters() {
  Hive.registerAdapter(PostModelAdapter()); //0
  Hive.registerAdapter(TargetUserAdapter()); //1
  Hive.registerAdapter(PostLocationsAdapter()); //2
  Hive.registerAdapter(PostTypeAdapter()); //3
  Hive.registerAdapter(PostVisibilityOptionAdapter()); //4
  Hive.registerAdapter(PostResponsesAdapter()); //5
  Hive.registerAdapter(PostTypeModelAdapter()); //6
  Hive.registerAdapter(FriendsModelUserAdapter()); //7
  Hive.registerAdapter(FriendsModelAdapter()); //8
  Hive.registerAdapter(MutualFriendModelAdapter()); //9
  Hive.registerAdapter(FriendsProfileModelAdapter()); //10
  Hive.registerAdapter(FriendModelAdapter()); //11
  Hive.registerAdapter(FriendsUserDataModelAdapter()); //12
  Hive.registerAdapter(FriendsTargetModelAdapter()); //13
  Hive.registerAdapter(FriendsLocationModelAdapter()); //14
  Hive.registerAdapter(UserWorkObjectAdapter()); //15
  Hive.registerAdapter(UserPlaceAdapter()); //16
  Hive.registerAdapter(UserSchoolObjectAdapter()); //17
  Hive.registerAdapter(InterestModelAdapter()); //18
  Hive.registerAdapter(UserAdapter()); //19
  Hive.registerAdapter(GenderAdapter()); //20
  Hive.registerAdapter(FriendsRelationAdapter()); //21
  Hive.registerAdapter(ConversationModelAdapter()); //22
  Hive.registerAdapter(ConversationUserModelAdapter()); //23
  Hive.registerAdapter(FriendRequestAdapter()); //24
  Hive.registerAdapter(BusinessProfileAdapter()); //25
  Hive.registerAdapter(EventInterestsAdapter()); //26
  Hive.registerAdapter(NearbyFriendAdapter()); //27
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  final log = CustomLogger(className: 'main');
  await Firebase.initializeApp();
  log.d('Handling a background message: ${message.messageId}');
}
