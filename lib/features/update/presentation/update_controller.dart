import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/presentation/catalog_providers.dart';
import '../../player/presentation/player_providers.dart';
import '../data/update_installer.dart';
import '../data/update_source.dart';
import '../domain/app_update.dart';

final updateSourceProvider =
    Provider<UpdateSource>((ref) => UpdateSource(ref.watch(dioProvider)));

/// A provider so tests never start an installer.
final updateInstallerProvider = Provider<Future<void> Function(File installer)>(
    (ref) => UpdateInstaller.run);

enum UpdateStep {
  available,
  downloading,

  /// Downloaded while a channel played; installs when the user says so.
  ready,
}

/// A newer KayCast and how far its installation got.
class UpdateState {
  const UpdateState(
    this.update, {
    this.step = UpdateStep.available,
    this.progress = 0,
    this.error,
    this.closed = false,
  });

  final AppUpdate update;
  final UpdateStep step;

  /// Of the download, 0 to 1.
  final double progress;
  final String? error;

  /// The user closed the banner; Settings still offers the update.
  final bool closed;

  /// What the banner and Settings say about it.
  String get status => switch (step) {
        UpdateStep.downloading => 'Downloading ${(progress * 100).floor()}%',
        UpdateStep.ready => 'Downloaded and ready to install.',
        UpdateStep.available =>
          error ?? 'KayCast ${update.version} is available.',
      };

  UpdateState _with(
          {UpdateStep? step, double? progress, String? error, bool? closed}) =>
      UpdateState(
        update,
        step: step ?? this.step,
        progress: progress ?? this.progress,
        error: error,
        closed: closed ?? this.closed,
      );
}

/// The newer KayCast, or null when this one is the newest or it is not
/// known. Looks when first read, then every [every].
final updateProvider =
    NotifierProvider<UpdateController, UpdateState?>(UpdateController.new);

class UpdateController extends Notifier<UpdateState?> {
  static const Duration every = Duration(hours: 12);

  @override
  UpdateState? build() {
    final timer = Timer.periodic(every, (_) => check());
    ref.onDispose(timer.cancel);
    unawaited(check());
    return null;
  }

  /// Offline or a broken list: nothing to tell, KayCast just works.
  Future<void> check() async {
    try {
      final update = await ref.read(updateSourceProvider).check();
      if (!ref.mounted || state?.step == UpdateStep.downloading) return;
      if (update == null) {
        state = null;
      } else if (state?.update.version != update.version) {
        state = UpdateState(update);
      }
    } on Object {
      // Tried again at the next check.
    }
  }

  void closeBanner() => state = state?._with(closed: true);

  /// Downloads (unless it is there already) and installs. A download that
  /// ends while a channel plays waits as [UpdateStep.ready], so a channel
  /// is never closed without the user saying so.
  Future<void> install() async {
    final start = state;
    if (start == null || start.step == UpdateStep.downloading) return;
    state = start._with(step: UpdateStep.downloading, progress: 0);
    var shown = 0.0;
    String error;
    try {
      final installer = await ref.read(updateSourceProvider).download(
        start.update,
        onProgress: (progress) {
          if (progress - shown < 0.01 || !ref.mounted) return;
          shown = progress;
          state = state?._with(progress: progress);
        },
      );
      if (!ref.mounted) return;
      if (start.step != UpdateStep.ready &&
          ref.read(playbackProvider).channel != null) {
        state = start._with(step: UpdateStep.ready);
        return;
      }
      await ref.read(updateInstallerProvider)(installer);
      return;
    } on UpdateException catch (e) {
      error = e.message;
    } on FileSystemException {
      error = 'Not saved. Free some space and try again.';
    } on DioException catch (e) {
      error = e.error is FileSystemException
          ? 'Not saved. Free some space and try again.'
          : 'Download stopped. Check your internet.';
    } on Object {
      error = 'Not installed. Try again.';
    }
    if (ref.mounted) {
      state = start._with(step: UpdateStep.available, error: error);
    }
  }
}
