import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase project configuration is injected at build/run time so credentials
/// and environment details do not get committed into the repository.
abstract final class BackendConfig {
  static const projectUrl = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured =>
      projectUrl.startsWith('https://') && publishableKey.isNotEmpty;

  static SupabaseClient get client {
    if (!isConfigured) {
      throw StateError(
        'The shared appointment service is not configured. Set SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY, then restart the app.',
      );
    }
    return Supabase.instance.client;
  }

  static Future<void> initialize() async {
    if (!isConfigured) return;
    await Supabase.initialize(url: projectUrl, publishableKey: publishableKey);
  }
}
