import 'entities.dart';

/// Where the app gets countries and channels from.
/// Screens depend on this interface, never on the API or database directly.
abstract interface class CatalogRepository {
  /// Countries that have at least one playable channel, sorted by name.
  Future<List<Country>> getCountries();

  /// Playable channels for one country, sorted by name.
  Future<List<Channel>> getChannels(String countryCode);

  /// Every playable channel, for search across all countries.
  Future<List<Channel>> allChannels();

  /// Downloads the latest catalog now, for example from Settings.
  /// Throws a `Failure` if there is no internet; the old data stays in use.
  Future<void> refresh();

  /// When the channel list was last downloaded, or null if never.
  Future<DateTime?> lastUpdated();
}
