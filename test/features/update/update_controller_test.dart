import 'dart:io';

import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaycast/app/theme.dart';
import 'package:kaycast/features/catalog/domain/entities.dart';
import 'package:kaycast/features/player/presentation/playback_controller.dart';
import 'package:kaycast/features/player/presentation/player_providers.dart';
import 'package:kaycast/features/update/data/update_source.dart';
import 'package:kaycast/features/update/domain/app_update.dart';
import 'package:kaycast/features/update/domain/app_version.dart';
import 'package:kaycast/features/update/presentation/update_banner.dart';
import 'package:kaycast/features/update/presentation/update_controller.dart';

class _Source implements UpdateSource {
  AppUpdate? update = _update();
  Object? problem;

  @override
  Future<AppUpdate?> check() async => problem == null ? update : throw problem!;

  @override
  Future<File> download(AppUpdate update,
      {void Function(double)? onProgress}) async {
    onProgress?.call(0.5);
    if (problem != null) throw problem!;
    return File('installer');
  }
}

/// No real video player in tests.
class _Playback extends PlaybackController {
  @override
  PlaybackState build() => const PlaybackState();

  void watch(Channel? channel) => state = PlaybackState(channel: channel);
}

const _channel = Channel(
  id: 'tz-1',
  name: 'Channel',
  countryCode: 'TZ',
  categories: [],
  streams: [],
);

AppUpdate _update([String version = '9.0.0']) => AppUpdate(
      version: AppVersion.tryParse(version)!,
      url: Uri.parse('${AppUpdate.releases}a/b.exe'),
      size: 27877633,
      sha256: 'a' * 64,
    );

void main() {
  late _Source source;
  late List<File> installed;
  late ProviderContainer container;

  setUp(() {
    source = _Source();
    installed = [];
    container = ProviderContainer(overrides: [
      updateSourceProvider.overrideWithValue(source),
      updateInstallerProvider
          .overrideWithValue((file) async => installed.add(file)),
      playbackProvider.overrideWith(_Playback.new),
    ]);
    addTearDown(container.dispose);
  });

  UpdateController controller() => container.read(updateProvider.notifier);
  UpdateState? now() => container.read(updateProvider);
  void watch(Channel? channel) =>
      (container.read(playbackProvider.notifier) as _Playback).watch(channel);

  test('a newer version is offered when the app starts', () async {
    await controller().check();
    expect(now()!.update.version, AppVersion.tryParse('9.0.0'));
    expect(now()!.status, 'KayCast 9.0.0 is available.');
  });

  test('being offline or up to date offers nothing', () async {
    source.problem = const SocketException('offline');
    await controller().check();
    expect(now(), isNull);

    source
      ..problem = null
      ..update = null;
    await controller().check();
    expect(now(), isNull);
  });

  test('checking again keeps a closed banner closed', () async {
    await controller().check();
    controller().closeBanner();
    await controller().check();
    expect(now()!.closed, isTrue);

    source.update = _update('9.1.0');
    await controller().check();
    expect(now()!.closed, isFalse, reason: 'a newer version is news');
  });

  test('the update installs at once when nothing plays', () async {
    await controller().check();
    await controller().install();
    expect(installed, hasLength(1));
  });

  test('a download never closes a channel; the user installs it', () async {
    await controller().check();
    watch(_channel);
    await controller().install();
    expect(installed, isEmpty);
    expect(now()!.step, UpdateStep.ready);

    await controller().install();
    expect(installed, hasLength(1));
  });

  test('a failed download says why and can be tried again', () async {
    await controller().check();
    source.problem = const UpdateException('Download failed. Try again.');
    await controller().install();
    expect(now()!.step, UpdateStep.available);
    expect(now()!.status, 'Download failed. Try again.');
  });

  testWidgets('the banner installs with one click and hides while watching',
      (tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: FluentApp(
        theme: AppTheme.dark,
        home: const ScaffoldPage(content: UpdateBanner()),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('KayCast 9.0.0 is available.'), findsOneWidget);

    watch(_channel);
    await tester.pumpAndSettle();
    expect(find.text('KayCast 9.0.0 is available.'), findsNothing);

    watch(null);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(installed, hasLength(1));
    expect(tester.takeException(), isNull);
    // Stops the 12-hour timer before the test ends.
    container.dispose();
  });
}
