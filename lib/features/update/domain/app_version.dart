/// A version like `0.2.1`, compared number by number (0.10.0 is newer than
/// 0.9.0). Anything after a `+` or `-` is ignored.
class AppVersion implements Comparable<AppVersion> {
  const AppVersion._(this._parts);

  final List<int> _parts;

  static final RegExp _shape =
      RegExp(r'^(\d{1,6})\.(\d{1,6})(?:\.(\d{1,6}))?(?:[+-].*)?$');

  /// Null for anything that is not a version.
  static AppVersion? tryParse(Object? text) {
    final match = text is String ? _shape.firstMatch(text.trim()) : null;
    if (match == null) return null;
    return AppVersion._(
        [for (var i = 1; i <= 3; i++) int.parse(match.group(i) ?? '0')]);
  }

  bool operator >(AppVersion other) => compareTo(other) > 0;

  @override
  int compareTo(AppVersion other) {
    for (var i = 0; i < 3; i++) {
      final order = _parts[i].compareTo(other._parts[i]);
      if (order != 0) return order;
    }
    return 0;
  }

  @override
  bool operator ==(Object other) =>
      other is AppVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hashAll(_parts);

  @override
  String toString() => _parts.join('.');
}
