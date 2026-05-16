import 'package:flutter/material.dart';

@immutable
abstract class Constants {
  const Constants._();

  /// This `String` contains nothing but `empty`
  static const String empty = "";

  /// This `String` contains `Space`
  static const String space = " ";

  /// This `String` contains a `comma`
  static const String comma = ",";

  ///
  static const dynamic intEmpty = null;

  /// `designSize`
  ///
  /// Application Figma Design Size
  ///
  /// Default is `[411 Width]` and `[823 Height]`
  ///
  /// Don't change this if you don't know about it
  static const Size designSize = Size(411, 823);
}
