import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  const SupabaseConfig._();

  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const apiBaseUrl = String.fromEnvironment(
    'SPACIMORE_API_URL',
    defaultValue: 'https://spacimore.vercel.app',
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  static Future<void> initialize() async {
    if (url.isEmpty && publishableKey.isEmpty) return;
    if (!isConfigured) {
      throw StateError(
        'Set both SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY to initialize Supabase.',
      );
    }

    await Supabase.initialize(url: url, publishableKey: publishableKey);
  }
}
