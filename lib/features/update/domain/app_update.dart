import 'app_version.dart';

/// A newer KayCast, as AppVault's `apps.json` describes it. The file's
/// format is in docs/updates.md; every KayCast ever installed reads it, so
/// fields may be added but never renamed or removed.
class AppUpdate {
  const AppUpdate({
    required this.version,
    required this.url,
    required this.size,
    required this.sha256,
  });

  final AppVersion version;
  final Uri url;

  /// Bytes, and the checksum the download must have.
  final int size;
  final String sha256;

  /// Installers come from here and nowhere else, whatever the file says.
  static const String releases =
      'https://github.com/kayombo-falcom/AppVault/releases/download/';

  static const int _maxSize = 500 * 1024 * 1024;

  /// The update for the app [id] in [apps] (the decoded `apps.json`), or
  /// null when [current] is the newest. Only a Windows setup (.exe) is
  /// offered.
  ///
  /// Throws a [FormatException] when the entry is missing or not safe to
  /// use, so a mistake in the file never looks like "you are up to date".
  static AppUpdate? read(
    Object? apps, {
    required String id,
    required AppVersion current,
  }) {
    final list = apps is Map ? apps['apps'] : null;
    final app = list is List
        ? list.whereType<Map<Object?, Object?>>().where((a) => a['id'] == id)
        : const <Map<Object?, Object?>>[];
    if (app.isEmpty) throw FormatException('no "$id" in the list');
    final entry = app.first;

    final version = AppVersion.tryParse(entry['version']);
    if (version == null) throw const FormatException('bad version');
    if (!(version > current)) return null;

    final url = Uri.tryParse('${entry['url']}');
    if (url == null ||
        !'$url'.startsWith(releases) ||
        url.hasQuery ||
        url.hasFragment ||
        !url.path.toLowerCase().endsWith('.exe')) {
      throw const FormatException('the installer is not on AppVault');
    }
    final sha256 = '${entry['sha256']}'.toLowerCase();
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(sha256)) {
      throw const FormatException('no checksum');
    }
    final size = entry['size'];
    if (size is! int || size <= 0 || size > _maxSize) {
      throw const FormatException('bad size');
    }

    return AppUpdate(
      version: version,
      url: url,
      size: size,
      sha256: sha256,
    );
  }
}
