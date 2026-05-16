import 'package:flutter/material.dart';

@immutable
abstract class AppSettings {
  const AppSettings._();

  /// Contains App `Name`
  static const String appName = "Noca";

  /// Contains App `width`
  static const double designWidth = 375;

  /// Contains App `height`
  static const double designHeight = 812;

  /// Contains App `debugMood`
  static const bool debugMood = false;

  /// Contains App `local`
  static get locale => const Locale('en');

  ///
  screenHeight(context) => MediaQuery.of(context).size.height;
  screenWidth(context) => MediaQuery.of(context).size.width;
}
