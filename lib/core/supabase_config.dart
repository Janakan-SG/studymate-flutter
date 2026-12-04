/// Supabase configuration for StudyMate.
///
/// Supabase provides the whole online backend:
///  - Auth     -> teacher accounts
///  - Postgres -> teachers and subjects tables
///  - Storage  -> uploaded study files
class SupabaseConfig {
  static const String url = 'https://lrdczqtkexxelwawhieq.supabase.co';

  /// Publishable key (older dashboards call this "anon public").
  static const String publishableKey =
      'sb_publishable_rgw3QOpWE-u2kar5JZG4yQ_6ZNxp7KA';

  /// Public storage bucket that holds the uploaded study files.
  static const String bucket = 'study-materials';

  /// True once the values above have been replaced with real ones.
  static bool get isConfigured =>
      !url.contains('YOUR-PROJECT') &&
      !publishableKey.contains('YOUR-PUBLISHABLE-KEY');
}
