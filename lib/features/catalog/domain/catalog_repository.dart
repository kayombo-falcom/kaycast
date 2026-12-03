import 'entities.dart';

/// Where the app gets countries and channels from.
/// Screens depend on this interface, never on the API or database directly.
abstract interface class CatalogRepository {
  /// Countries that have at least one playable channel, sorted by name.
  Future<List<Country>> getCountries();

  /// Playable channels for one country, sorted by name.
  Future<List<Channel>> getChannels(String countryCode);
}
