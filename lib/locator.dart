import 'package:noca/core/config/config.dart';
import 'package:noca/core/enums/env.dart';
import 'package:noca/core/repo/conversation_repository/conversation_repository.dart';
import 'package:noca/core/repo/feed_repository/feed_repository.dart';
import 'package:noca/core/repo/friends_repository/friends_repository.dart';
import 'package:noca/core/repo/map_repository/map_repository.dart';
import 'package:noca/core/repo/profile_repository/profile_repository.dart';
import 'package:noca/core/services/api_services.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/core/services/chat_services.dart';
import 'package:noca/core/services/connectivity_service.dart';
import 'package:noca/core/services/database_service.dart';
import 'package:noca/core/services/file_picker_service.dart';
import 'package:noca/core/services/local_storage_service.dart';
import 'package:noca/core/services/location_service.dart';
import 'package:noca/core/services/notifications_service.dart';
import 'package:get_it/get_it.dart';
import 'package:noca/core/services/version_update_service.dart';

GetIt locator = GetIt.instance;

setupLocator(Env env) async {
  // Core configuration
  locator.registerSingleton(Config(env));
  locator.registerSingleton<ConnectivityService>(ConnectivityService());

  // Other services
  locator.registerSingleton(LocalStorageService());
  locator.registerSingleton(LocationService());
  locator.registerSingleton(NotificationsService());
  locator.registerSingleton<ApiServices>(ApiServices());
  locator.registerLazySingleton<DatabaseService>(() => DatabaseService());
  locator.registerSingleton<AuthService>(AuthService());
  locator.registerSingleton<ChatService>(ChatService());
  locator.registerLazySingleton(() => FilePickerService());
  locator.registerSingleton(VersionUpdateService());
  locator.registerLazySingleton<FeedRepository>(() => FeedRepository());
  locator.registerLazySingleton<FriendsRepository>(() => FriendsRepository());
  locator.registerLazySingleton<ProfileRepository>(() => ProfileRepository());
  locator.registerLazySingleton<MapRepository>(() => MapRepository());
  locator.registerLazySingleton<ConversationRepository>(
      () => ConversationRepository());
}
//+13039211694
//CVBOne23!
