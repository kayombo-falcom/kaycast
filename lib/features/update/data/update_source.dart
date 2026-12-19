import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/constants/app_info.dart';
import '../domain/app_update.dart';
import '../domain/app_version.dart';

/// Why an update did not work, written for people.
class UpdateException implements Exception {
  const UpdateException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Asks AppVault for the newest KayCast and downloads it.
class UpdateSource {
  UpdateSource(this._dio, {Future<Directory> Function()? folder})
      : _folder = folder ?? _defaultFolder;

  final Dio _dio;
  final Future<Directory> Function() _folder;

  /// Filled in by AppVault's own workflow at each release. Installed apps
  /// keep asking this address forever: it must never move.
  static const String feed =
      'https://kayombo-falcom.github.io/AppVault/apps.json';

  static const String appId = 'kaycast';

  static Future<Directory> _defaultFolder() async =>
      Directory(p.join((await getTemporaryDirectory()).path, 'kaycast_update'));

  /// The newer version, or null when this one is the newest.
  Future<AppUpdate?> check() async {
    final answer = await _dio.get<String>(feed,
        options: Options(responseType: ResponseType.plain));
    final update = AppUpdate.read(
      jsonDecode(answer.data ?? ''),
      id: appId,
      current: AppVersion.tryParse(AppInfo.version)!,
    );
    if (update == null) await _clear();
    return update;
  }

  /// The installer of [update], checked against its published checksum. One
  /// that was downloaded before is used again.
  Future<File> download(
    AppUpdate update, {
    void Function(double progress)? onProgress,
  }) async {
    final folder = await _folder();
    final file = File(p.join(folder.path, 'KayCast-${update.version}.exe'));
    if (await file.exists() && await _matches(file, update)) return file;

    await _clear();
    await folder.create(recursive: true);
    final part = File('${file.path}.part');
    final stop = CancelToken();
    await _dio.downloadUri(
      update.url,
      part.path,
      cancelToken: stop,
      onReceiveProgress: (received, _) {
        if (received > update.size) {
          stop.cancel('too large');
        } else {
          onProgress?.call(received / update.size);
        }
      },
    );
    if (!await _matches(part, update)) {
      await _clear();
      throw const UpdateException('Download failed. Try again.');
    }
    return part.rename(file.path);
  }

  static Future<bool> _matches(File file, AppUpdate update) async {
    if (await file.length() != update.size) return false;
    final path = file.path;
    final digest =
        await Isolate.run(() => sha256.bind(File(path).openRead()).first);
    return '$digest' == update.sha256;
  }

  /// An installer is of no use once it has run.
  Future<void> _clear() async {
    try {
      final folder = await _folder();
      if (await folder.exists()) await folder.delete(recursive: true);
    } on FileSystemException {
      // In use or gone; the next check tries again.
    }
  }
}
