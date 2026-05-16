/// Provide extra extension on int nullable type
extension MapExtendedExtensions on Map? {
  /// `validateNull`
  ///
  /// If `Map` contains null then return a empty `Map`
  /// otherwise return given `Map`
  Map get validateNull => (this ?? {});

  /// `isEmpty`
  ///
  /// If given `int` is null then return `true` otherwise `false`
  bool get isEmpty => (this == null);

  /// `isNotEmpty`
  ///
  /// If given `int` is null then return `false` otherwise `true`
  bool get isNotEmpty => (this != null);
}
