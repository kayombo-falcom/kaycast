import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaycast/features/update/data/update_source.dart';
import 'package:kaycast/features/update/domain/app_update.dart';
import 'package:kaycast/features/update/domain/app_version.dart';

class _Server implements HttpClientAdapter {
  _Server(this.body);

  List<int> body;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    calls++;
    return ResponseBody.fromBytes(body, 200);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  final installer = List<int>.generate(5000, (i) => i % 251);
  final update = AppUpdate(
    version: AppVersion.tryParse('0.4.0')!,
    url: Uri.parse('${AppUpdate.releases}kaycast-v0.4.0/setup.exe'),
    size: installer.length,
    sha256: '${sha256.convert(installer)}',
  );
  late Directory folder;
  late _Server server;
  late UpdateSource source;

  setUp(() async {
    final base = await Directory.systemTemp.createTemp('kaycast_update_test');
    addTearDown(() => base.delete(recursive: true));
    folder = Directory('${base.path}/update');
    server = _Server(installer);
    source = UpdateSource(
      Dio()..httpClientAdapter = server,
      folder: () async => folder,
    );
  });

  test('a matching download is kept and not downloaded twice', () async {
    var progress = 0.0;
    final file = await source.download(update, onProgress: (p) => progress = p);
    expect(await file.readAsBytes(), installer);
    expect(progress, 1);

    expect((await source.download(update)).path, file.path);
    expect(server.calls, 1);
  });

  test('a changed installer is refused and deleted', () async {
    server.body = [...installer]..[100] ^= 1;
    await expectLater(source.download(update), throwsA(isA<UpdateException>()));
    expect(await folder.exists(), isFalse);
  });

  test('a file changed after the download is fetched again', () async {
    final file = await source.download(update);
    await file.writeAsBytes([...installer]..[0] ^= 1);
    expect(await (await source.download(update)).readAsBytes(), installer);
    expect(server.calls, 2);
  });
}
