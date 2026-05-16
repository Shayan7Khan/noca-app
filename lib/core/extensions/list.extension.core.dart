/// Add Extra Functions and Methods on `List`
extension CustomListExtension<T> on List<T>? {
  /// `isNotEmpty`
  ///
  /// Check if given `List` contains `data`
  ///
  /// then return `true` otherwise `false`
  bool get isNotEmpty => validateNull.isNotEmpty;

  /// `isEmpty`
  ///
  /// Check if given `List` contains `data`
  ///
  /// then return `false` otherwise `true`
  bool get isEmpty => validateNull.isEmpty;

  /// `validateNull`
  ///
  /// If `List` is `null` then return a empty `List` otherwise return given data
  List<T> get validateNull => (this ?? <T>[]);
}
