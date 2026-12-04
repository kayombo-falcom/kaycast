import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/catalog/domain/entities.dart';
import '../features/catalog/presentation/catalog_providers.dart';
import '../features/search/presentation/search_providers.dart';

/// The screens of the app shell.
enum AppView { home, search, live, favorites, recent, watching, settings }

/// Which screen the shell shows. Remembers the screen before Watching, so
/// Back returns there.
class CurrentView extends Notifier<AppView> {
  AppView _beforeWatching = AppView.home;

  @override
  AppView build() => AppView.home;

  void show(AppView view) {
    if (view == AppView.watching && state != AppView.watching) {
      _beforeWatching = state;
    }
    _go(view);
  }

  /// Leaves Watching for the screen it was opened from.
  void back() => _go(_beforeWatching);

  /// Every screen opens with empty search boxes.
  void _go(AppView view) {
    if (view != state) {
      ref.read(searchQueryProvider.notifier).set('');
      ref
          .read(searchOptionsProvider.notifier)
          .update(ref.read(searchOptionsProvider).copyWith(query: ''));
    }
    state = view;
  }
}

final currentViewProvider =
    NotifierProvider<CurrentView, AppView>(CurrentView.new);

/// Plays [channel] and opens Watching. Also switches to the channel's
/// country, so the side list and Up/Down follow it; YouTube stations leave
/// the country as it is, so the two kinds never mix.
void watchChannel(WidgetRef ref, Channel channel) {
  if (!channel.isYouTube) {
    ref.read(selectedCountryProvider.notifier).select(channel.countryCode);
  }
  ref.read(selectedChannelProvider.notifier).select(channel);
  ref.read(currentViewProvider.notifier).show(AppView.watching);
}
