import 'package:noca/core/constants/constants.meta.dart';

/// Provide extra extension on int nullable type
extension IntExtendedExtensions on int? {
  /// `isEmpty`
  ///
  /// If given `int` is null then return `true` otherwise `false`
  bool get isEmpty => (this == null);

  /// `isNotEmpty`
  ///
  /// If given `int` is null then return `false` otherwise `true`
  bool get isNotEmpty => (this != null);

  ///
  ///
  int get validateNull => (this ?? Constants.intEmpty);
}
