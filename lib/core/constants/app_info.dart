/// Who made the app and where to find it. Shown in About.
class AppInfo {
  const AppInfo._();

  static const String name = 'KayCast';

  /// Keep in step with `version` in pubspec.yaml.
  static const String version = '0.3.0';

  static const String developer = 'Hirorims Kayombo';
  static const String year = '2026';

  static const String portfolioUrl = 'https://hirorims.netlify.app';
  static const String profileUrl = 'https://github.com/kayombo-falcom';

  /// Formspree form that delivers "Send feedback" to the developer.
  static const String feedbackFormId = 'mwlbelob';

  /// The Kay Analytics database (Supabase: Project Settings > API) that
  /// anonymous usage counts go to. The anon key is public by design: the
  /// database only lets it add events, never read them. Empty: nothing is
  /// sent.
  static const String usageUrl = '';
  static const String usageKey = '';
}
