/// iptv-org API: free static JSON, no key needed.
/// Docs: https://github.com/iptv-org/api
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://iptv-org.github.io/api/';

  static const String countries = 'countries.json';
  static const String channels = 'channels.json';
  static const String streams = 'streams.json';
  static const String logos = 'logos.json';
  static const String blocklist = 'blocklist.json';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 60);

  /// How old the cached catalog may get before it is downloaded again.
  static const Duration cacheMaxAge = Duration(hours: 24);

  /// How long a stream may try to start before the next one is tried.
  static const Duration streamStartTimeout = Duration(seconds: 10);
}
