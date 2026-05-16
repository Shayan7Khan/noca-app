/// Provide Extended Version of Extensions on `bool` Data Type
extension BoolExtendedExtensions on bool? {
  /// `isTrue`
  ///
  /// Check given if given data is null then return `false`
  ///
  /// Otherwise return data value
  bool get isTrue => (this ?? false);

  /// `isFalse`
  ///
  /// Check given if given data is null then return `true`
  ///
  /// Otherwise return data value
  bool get isFalse => (this ?? true);
}
