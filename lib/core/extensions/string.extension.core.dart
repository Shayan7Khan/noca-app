import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noca/core/constants/constants.meta.dart';

/// Provide extra extension on String nullable type
extension StringExtendedExtensions on String? {
  /// `validateNull`
  ///
  /// If `String` contains null then return a empty `String`
  /// otherwise return given `String`
  String get validateNull => (this ?? Constants.empty);

  /// `isEmpty`
  ///
  /// If given `String` is empty then return `false` otherwise `true`
  bool get isEmpty => validateNull.isEmpty;

  /// `isNotEmpty`
  ///
  /// If given `String` is not empty then return `true` otherwise `false`
  bool get isNotEmpty => validateNull.isNotEmpty;

  /// `isProperURL`
  ///
  /// Check Provided `String` is Proper `Url` Type or Not
  bool get isProperURL {
    // Make sure provided string is not empty
    if (validateNull.isNotEmpty) {
      try {
        // Apply is URL function
        return validateNull.isURL || Uri.parse(validateNull).isAbsolute;
      } catch (e) {
        /// Print Error in Debug Console
        if (kDebugMode) {
          Get.log(
            "StringExtendedExtensions isProperURL Error: ${e.toString()}",
          );
        }
      }
    }
    // provided string is empty so we can't apply URL checker
    return false;
  }

  /// `findSize`
  ///
  /// Find TextSize based on Given `String` and `TextStyle`
  ///
  /// It will calculate how much height this `String` characters will take
  ///
  /// `return` data type will be in `Size`
  Size findSize({TextStyle? style, int maxLines = 1}) {
    /// Get Text Details in painter Variable
    final TextPainter painter = TextPainter(
      maxLines: maxLines,
      textDirection: TextDirection.ltr,
      text: TextSpan(text: this, style: style ?? const TextStyle()),
    )..layout(minWidth: 0, maxWidth: double.infinity);
    // return size
    return painter.size;
  }

  /// `capitalizeWithSafe`
  ///
  /// Will `capitalize` first character if possible otherwise return same `String`
  String get capitalizeWithSafe => validateNull.capitalizeFirst ?? validateNull;

  /// `isSame()` function
  ///
  /// will check if provided and attached values
  ///
  /// are same in `toLowerCase()` then return `true` otherwise `false`
  bool isSame(String v) => (validateNull.toLowerCase() == v.toLowerCase());

  /// This function will check `Space` in given `String`
  bool get hasSpace => validateNull.contains(Constants.space);

  ///

  ///isValidEmail
  ///
  ///will check email if provided
  ///
  ///and contain all these things
  bool get isValidEmail => RegExp(
          r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$')
      .hasMatch(this ?? validateNull);
}
