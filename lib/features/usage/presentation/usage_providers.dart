import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/domain/entities.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../library/presentation/library_providers.dart';
import '../../search/presentation/search_providers.dart';
import '../data/usage_reporter.dart';

/// Anonymous usage counts for Kay Analytics. `KayCastApp` starts it;
/// anything may [UsageReporter.track] before that.
final usageProvider = Provider<UsageReporter>((ref) {
  final reporter = UsageReporter(() => ref.read(libraryStoreProvider));
  ref.onDispose(reporter.dispose);
  return reporter;
});

/// What the dashboard shows for a channel that played: its country's name
/// and its first category, as people read them.
Map<String, Object?> channelProps(Ref ref, Channel channel) {
  final countries = ref.read(countriesProvider).value ?? const <Country>[];
  final country =
      countries.where((c) => c.code == channel.countryCode).firstOrNull;
  return {
    'channel_id': channel.id,
    'channel_name': channel.name,
    if (country != null || channel.countryCode.isNotEmpty)
      'country': country?.name ?? channel.countryCode,
    if (channel.categories.firstOrNull case final category?)
      'category': categoryLabel(category),
    'source': channel.isYouTube ? 'youtube' : 'iptv',
  };
}
