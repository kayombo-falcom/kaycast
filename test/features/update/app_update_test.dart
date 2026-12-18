import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaycast/core/constants/app_info.dart';
import 'package:kaycast/features/update/domain/app_update.dart';
import 'package:kaycast/features/update/domain/app_version.dart';

AppVersion v(String text) => AppVersion.tryParse(text)!;

const _url = '${AppUpdate.releases}kaycast-v0.4.0/KayCast-Setup-0.4.0.exe';

Map<String, Object?> _feed([Map<String, Object?> change = const {}]) => {
      'apps': [
        {'id': 'kayflix', 'version': '9.9.9'},
        {
          'id': 'kaycast',
          'version': '0.4.0',
          'url': _url,
          'size': 27877633,
          'sha256': 'a' * 64,
          ...change,
        },
      ],
    };

AppUpdate? _read(Object? feed, {String current = '0.3.0'}) =>
    AppUpdate.read(feed, id: 'kaycast', current: v(current));

void main() {
  test('versions are compared number by number', () {
    expect(v('0.10.0') > v('0.9.9'), isTrue);
    expect(v('1.0') > v('0.99.99'), isTrue);
    expect(v('0.3.0+7') > v('0.3.0'), isFalse);
    expect(v('0.3.0'), v('0.3'));
    for (final bad in [null, '', 'v1.0.0', '1', '1.x.0', 3]) {
      expect(AppVersion.tryParse(bad), isNull);
    }
  });

  test('a newer version is offered, the same or an older one is not', () {
    expect(_read(_feed())!.version, v('0.4.0'));
    expect(_read(_feed(), current: '0.4.0'), isNull);
    expect(_read(_feed(), current: '0.5.0'), isNull);
  });

  test('installers from anywhere but AppVault are refused', () {
    for (final url in [
      'https://evil.example/KayCast-Setup.exe',
      'http://github.com/kayombo-falcom/AppVault/releases/download/a/b.exe',
      'https://github.com/someone/AppVault/releases/download/a/b.exe',
      '${AppUpdate.releases}../../../../someone/x/releases/download/a/b.exe',
      '${AppUpdate.releases}kaycast-v0.4.0/KayCast.zip',
      null,
    ]) {
      expect(() => _read(_feed({'url': url})), throwsFormatException,
          reason: '$url');
    }
  });

  test('an entry without a proper checksum or size is refused', () {
    for (final change in [
      {'sha256': null},
      {'sha256': 'abc'},
      {'size': 0},
      {'size': '27877633'},
      {'version': 'new'},
    ]) {
      expect(() => _read(_feed(change)), throwsFormatException);
    }
    expect(() => _read('nonsense'), throwsFormatException);
    expect(() => _read({'apps': <Object>[]}), throwsFormatException);
  });

  // A wrong number here offers the same update forever, or never.
  test('the version is the same everywhere it is written', () {
    final version = v(AppInfo.version);
    String find(String file, String pattern) =>
        RegExp(pattern).firstMatch(File(file).readAsStringSync())!.group(1)!;
    expect(v(find('pubspec.yaml', r'\nversion: (\S+)')), version);
    expect(find('pubspec.yaml', r'msix_version: (\S+)'), '$version.0');
    expect(v(find('installer/kaycast.iss', r'#define AppVersion "(.+)"')),
        version);
  });
}
