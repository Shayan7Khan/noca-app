import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_in_store_app_version_checker/flutter_in_store_app_version_checker.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_update/in_app_update.dart';

import 'package:logger/logger.dart';
import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:noca/ui/screens/app_updates/update_view.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class VersionUpdateService {
  Logger log = CustomLogger(className: 'VersionUpdateService');
  static final VersionUpdateService _instance =
      VersionUpdateService._internal();

  factory VersionUpdateService() => _instance;

  VersionUpdateService._internal();

  // Simulating fetching latest version

  // Replace with API response

  /// Returns `true` if the app should continue loading
  Future<bool> checkForUpdate(BuildContext context) async {
    final String? latestVersion = await _fetchLatestVersion();
    final String currentVersion = await _getCurrentVersion();

    log.w("APP current Verison: $currentVersion");
    log.w("APP Latest Verison: $latestVersion");

    if (latestVersion != null &&
        latestVersion.isNotEmpty &&
        _isVersionNewer(currentVersion, latestVersion)) {
      return await _showUpdateDialog(context);
    }

    return true; // Proceed with app if no update is needed
  }

  static Future<String> _getCurrentVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }

  static Future<String?> _fetchLatestVersion() async {
    try {
      final checker = InStoreAppVersionChecker();
      final result = await checker.checkUpdate();
      return result.newVersion; // Correct field for latest store version
    } catch (e) {
      debugPrint('Error fetching latest version: $e');
      return null;
    }
  }

  static bool _isVersionNewer(String current, String latest) {
    List<int> currentParts = current.split('.').map(int.parse).toList();
    List<int> latestParts = latest.split('.').map(int.parse).toList();

    for (int i = 0; i < latestParts.length; i++) {
      if (i >= currentParts.length || latestParts[i] > currentParts[i]) {
        return true;
      } else if (latestParts[i] < currentParts[i]) {
        return false;
      }
    }
    return false;
  }

  Future<bool> _showUpdateDialog(BuildContext context) async {
    return await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
      barrierColor: Colors.black, // Dim the background
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Material(
          color: Colors.transparent,
          child: UpdateView(
            onUpdate: () {
              GoRouter.of(context)
                  .pop(false); // Return false if update is selected
              _triggerUpdate();
            },
            onCancel: () async {
              await Future.delayed(
                  const Duration(seconds: 2)); // Simulate delay
              return true; // Allow app to continue
            },
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1), // Slide up from bottom
            end: Offset.zero,
          ).animate(animation),
          child: child,
        );
      },
    ).then((value) => value ?? true); // Ensure a valid bool return value
  }

  Future<void> _triggerUpdate() async {
    if (Platform.isAndroid) {
      //for testing
      // _openPlayStore();
      // for release
      _performAndroidUpdate();
    } else if (Platform.isIOS) {
      _launchAppStore();
    }
  }

  void _launchAppStore() async {
    const String appStoreUrl =
        'https://apps.apple.com/us/app/noca-app/id6444784448'; // Replace with your actual App Store URL
    final Uri url = Uri.parse(appStoreUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      debugPrint("Could not launch App Store URL");
    }
  }

  Future<void> _performAndroidUpdate() async {
    try {
      AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();
      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        InAppUpdate.performImmediateUpdate().catchError((e) {
          debugPrint("Error during update: $e");
          return AppUpdateResult
              .inAppUpdateFailed; // Return a valid AppUpdateResult
        });
      } else {
        debugPrint("No update available.");
      }
    } catch (e) {
      debugPrint("Error checking for in-app update: $e");
    }
  }

  // void _openPlayStore() async {
  //   final Uri url = Uri.parse(
  //       'https://play.google.com/store/apps/details?id=com.meetnoca.app&hl=en-US'); // Replace with your app package
  //   if (await canLaunchUrl(url)) {
  //     await launchUrl(url, mode: LaunchMode.externalApplication);
  //   } else {
  //     debugPrint("Could not open Play Store");
  //   }
  // }
}
