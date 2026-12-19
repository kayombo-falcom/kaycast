import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/constants/app_info.dart';
import '../../library/data/library_store.dart';
import 'device_model.dart';

/// One event, as the Kay Analytics `events` table takes it.
@immutable
class UsageEvent {
  const UsageEvent(this.event, [this.props = const {}]);

  final String event;
  final Map<String, Object?> props;

  Map<String, Object?> toJson() => {'event': event, 'props': props};

  static UsageEvent? fromJson(Object? json) => switch (json) {
        {'event': final String event, 'props': final Map<Object?, Object?> p} =>
          UsageEvent(event, p.cast<String, Object?>()),
        _ => null,
      };
}

/// Sends anonymous usage counts (channels watched, streams that failed…) to
/// the developer's Kay Analytics dashboard.
///
/// Each event carries a random install id made on this device, the
/// version and the system; `app_opened` also the device model. Nothing
/// else about the person: no name, device name, email, file path, search
/// or web address. Nothing leaves the device
/// when [AppInfo.usageUrl] is empty.
///
/// Events wait in a queue, saved in the settings table, and go out in
/// batches: none is lost when the app closes or the device is offline, and
/// none of it ever slows the app or shows an error.
class UsageReporter {
  /// [store] is only asked for in [start]: a reporter that never starts
  /// never opens the database.
  UsageReporter(
    LibraryStore Function() store, {
    Dio? dio,
    String url = AppInfo.usageUrl,
    String key = AppInfo.usageKey,
    String? platform,
    this.version = AppInfo.version,
    Future<String?> Function() deviceModel = readDeviceModel,
    this.delay = const Duration(seconds: 2),
    this.retryAfter = const Duration(minutes: 2),
  })  : _storeOf = store,
        _url = url.endsWith('/') ? url.substring(0, url.length - 1) : url,
        _key = key,
        _deviceModel = deviceModel,
        platform = platform ?? (Platform.isAndroid ? 'android' : 'windows'),
        _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 20),
              validateStatus: (_) => true,
            ));

  /// The `app` column: how the dashboard knows these are KayCast's.
  static const String app = 'kaycast';

  /// Kept at most while offline; the oldest go first.
  static const int maxQueued = 300;
  static const int batchSize = 100;

  static const String _idKey = 'usage_install_id';
  static const String _versionKey = 'usage_last_version';
  static const String _queueKey = 'usage_queue';

  final LibraryStore Function() _storeOf;
  late final LibraryStore _store = _storeOf();
  final Dio _dio;
  final String _url;
  final String _key;
  final Future<String?> Function() _deviceModel;

  /// `windows` or `android`: the only values the table takes.
  final String platform;
  final String version;

  /// How long events gather before a batch goes out.
  final Duration delay;

  /// The next try after the server could not be reached.
  final Duration retryAfter;

  final List<UsageEvent> _queue = [];
  bool _started = false;
  bool _enabled = false;
  String? _installId;
  Timer? _timer;
  Future<void>? _sending;

  /// There is somewhere to send to.
  bool get configured => _url.isNotEmpty && _key.isNotEmpty;

  /// Events not sent yet, oldest first.
  @visibleForTesting
  List<UsageEvent> get queued => List.unmodifiable(_queue);

  @visibleForTesting
  String? get installId => _installId;

  /// Reads the install id and what was not sent last time, then records
  /// the start (`app_opened`, and `update_installed` after an update).
  Future<void> start() async {
    if (_started) return;
    _started = true;
    _enabled = configured;
    try {
      final saved = await _store.setting(_idKey);
      final first = saved == null;
      _installId = saved ?? newInstallId();
      final previous = await _store.setting(_versionKey);
      if (first) await _store.setSetting(_idKey, _installId!);
      if (previous != version) await _store.setSetting(_versionKey, version);
      if (!_enabled) return;
      _queue.insertAll(0, _decode(await _store.setting(_queueKey)));
      final model = await _deviceModel();
      track('app_opened', {
        'first': first,
        if (model != null) 'device_model': model,
      });
      if (previous != null && previous != version) {
        track('update_installed', {'from': previous, 'to': version});
      }
    } on Object catch (error) {
      debugPrint('KayCast: usage counts are off this time: $error');
      _enabled = false;
      _queue.clear();
    }
  }

  /// Records [event]. Safe to call at any time, also before [start]: the
  /// event waits for it.
  void track(String event, [Map<String, Object?> props = const {}]) {
    if (!configured || (_started && !_enabled)) return;
    _queue.add(UsageEvent(event, props));
    if (_queue.length > maxQueued) {
      _queue.removeRange(0, _queue.length - maxQueued);
    }
    if (!_started) return;
    unawaited(_save());
    _timer ??= Timer(delay, () => unawaited(flush()));
  }

  /// Sends what is waiting now, for example when the app goes to the
  /// background. Never throws.
  Future<void> flush() =>
      _sending ??= _send().whenComplete(() => _sending = null);

  Future<void> _send() async {
    _timer?.cancel();
    _timer = null;
    var retry = false;
    while (_started && _enabled && _installId != null && _queue.isNotEmpty) {
      final batch = _queue.take(batchSize).toList();
      final int status;
      try {
        final response = await _dio.post<void>(
          '$_url/rest/v1/events',
          options: Options(headers: {
            'apikey': _key,
            'Authorization': 'Bearer $_key',
            'Content-Type': 'application/json',
            'Prefer': 'return=minimal',
          }),
          data: [
            for (final e in batch)
              {
                'app': app,
                'install_id': _installId,
                'event': e.event,
                'props': e.props,
                'version': version,
                'platform': platform,
              },
          ],
        );
        status = response.statusCode ?? 0;
      } on Object {
        retry = true; // Offline: try again later.
        break;
      }
      final sent = status >= 200 && status < 300;
      // Refused for good (a bad event or a wrong key): sending it again
      // would fail the same way forever.
      final refused =
          status >= 400 && status < 500 && status != 408 && status != 429;
      if (!sent && !refused) {
        retry = true;
        break;
      }
      if (refused) debugPrint('KayCast: usage counts refused ($status)');
      _queue.removeWhere(batch.contains);
    }
    await _save();
    if (retry && _enabled && _queue.isNotEmpty) {
      _timer = Timer(retryAfter, () => unawaited(flush()));
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _save() async {
    try {
      await _store.setSetting(
          _queueKey, jsonEncode([for (final e in _queue) e.toJson()]));
    } on Object {
      // The database is closing: what is in memory is lost, nothing more.
    }
  }

  static List<UsageEvent> _decode(String? json) {
    if (json == null) return const [];
    try {
      final list = jsonDecode(json);
      if (list is! List) return const [];
      return [
        for (final item in list)
          if (UsageEvent.fromJson(item) case final event?) event,
      ];
    } on FormatException {
      return const [];
    }
  }

  /// A random (version 4) UUID: the same on this device from now on, and
  /// tied to nothing else.
  static String newInstallId([Random? random]) {
    final r = random ?? Random.secure();
    final bytes = List<int>.generate(16, (_) => r.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
