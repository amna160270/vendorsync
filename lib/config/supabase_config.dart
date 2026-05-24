import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Supabase credentials loaded from `.env` at startup.
///
/// Copy `.env.example` to `.env` and set your project URL and anon key from
/// Supabase Dashboard → Project Settings → API.
class SupabaseConfig {
  SupabaseConfig._();

  static String get url => dotenv.env['SUPABASE_URL']?.trim() ?? '';

  static String get anonKey => dotenv.env['SUPABASE_ANON_KEY']?.trim() ?? '';

  static bool get isConfigured =>
      url.isNotEmpty &&
      anonKey.isNotEmpty &&
      anonKey != 'your_supabase_anon_key_here';

  static void assertConfigured() {
    if (!isConfigured) {
      throw StateError(
        'Supabase is not configured. Copy .env.example to .env and set '
        'SUPABASE_URL and SUPABASE_ANON_KEY from Supabase → Settings → API.',
      );
    }
  }
}
