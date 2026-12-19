import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaycast/core/database/app_database.dart';
import 'package:kaycast/features/library/data/library_store.dart';
import 'package:kaycast/features/usage/data/usage_reporter.dart';

/// Answers every request with [status] and remembers what was sent.
class _Server implements HttpClientAdapter {
  int status = 201;
  bool offline = false;
  final List<RequestOptions> requests = [];

  List<Map<String, Object?>> get rows => [
        for (final r in requests)
          for (final row in r.data as List) row as Map<String, Object?>,
      ];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (offline) {
      throw DioException.connectionError(
          requestOptions: options, reason: 'offline');
    }
    requests.add(options);
    return ResponseBody.fromString('', status);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late AppDatabase db;
  late _Server server;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    server = _Server();
  });
  tearDown(() => db.close());

  UsageReporter make(
      {String version = '1.0.0', String url = 'https://x.supabase.co'}) {
    final dio = Dio(BaseOptions(validateStatus: (_) => true))
      ..httpClientAdapter = server;
    return UsageReporter(() => LibraryStore(db),
        dio: dio,
        url: url,
        key: 'anon-key',
        platform: 'windows',
        version: version,
        delay: const Duration(hours: 1),
        retryAfter: const Duration(hours: 1));
  }

  test('sends app_opened with first: true, then first: false next time',
      () async {
    final first = make();
    await first.start();
    await first.flush();
    final id = first.installId;

    final request = server.requests.single;
    expect(request.uri.toString(), 'https://x.supabase.co/rest/v1/events');
    expect(request.headers['apikey'], 'anon-key');
    expect(request.headers['Authorization'], 'Bearer anon-key');
    expect(server.rows.single, {
      'app': 'kaycast',
      'install_id': id,
      'event': 'app_opened',
      'props': {'first': true},
      'version': '1.0.0',
      'platform': 'windows',
    });

    final second = make();
    await second.start();
    await second.flush();
    expect(second.installId, id);
    expect(server.rows.last['props'], {'first': false});
  });

  test('a new version sends update_installed', () async {
    await make(version: '1.0.0').start();
    final updated = make(version: '1.1.0');
    await updated.start();
    await updated.flush();
    expect(server.rows.last['event'], 'update_installed');
    expect(server.rows.last['props'], {'from': '1.0.0', 'to': '1.1.0'});
  });

  test('events before start wait for it', () async {
    final reporter = make();
    reporter.track('channel_played', {'film_id': 'a'});
    await reporter.start();
    await reporter.flush();
    expect(server.rows.map((r) => r['event']),
        containsAll(['channel_played', 'app_opened']));
  });

  test('offline: events are kept, also after a restart, and sent later',
      () async {
    server.offline = true;
    final reporter = make();
    await reporter.start();
    reporter.track('channel_played');
    await reporter.flush();
    expect(reporter.queued, hasLength(2));
    reporter.dispose();

    server.offline = false;
    final next = make();
    await next.start();
    await next.flush();
    expect(server.rows.map((r) => r['event']).toList(),
        ['app_opened', 'channel_played', 'app_opened']);
    expect(next.queued, isEmpty);
  });

  test('a server error keeps the events; a refusal drops them', () async {
    server.status = 503;
    final reporter = make();
    await reporter.start();
    await reporter.flush();
    expect(reporter.queued, hasLength(1));

    server.status = 400;
    await reporter.flush();
    expect(reporter.queued, isEmpty);
  });

  test('no address: nothing is queued at all', () async {
    final reporter = make(url: '');
    await reporter.start();
    reporter.track('channel_played');
    expect(reporter.queued, isEmpty);
  });

  test('install ids are version 4 UUIDs', () {
    final id = UsageReporter.newInstallId();
    expect(
        id,
        matches(RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    expect(UsageReporter.newInstallId(), isNot(id));
  });
}
