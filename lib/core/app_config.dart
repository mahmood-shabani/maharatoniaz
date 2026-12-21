class AppConfig {
  static const _rawSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  // Supabase.initialize expects the project root URL, not the REST endpoint.
  // Normalize older/misconfigured secrets that contain /rest/v1 or trailing slashes.
  static String get supabaseUrl {
    var url = _rawSupabaseUrl.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    if (url.endsWith('/rest/v1')) {
      url = url.substring(0, url.length - '/rest/v1'.length);
    }
    return url;
  }

  static bool get isSupabaseConfigured =>
      supabaseUrl.startsWith('https://') &&
      supabasePublishableKey.startsWith('sb_publishable_');

  static const appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '0.5.9',
  );
}
