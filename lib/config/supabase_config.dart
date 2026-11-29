import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // Isi lewat --dart-define=SUPABASE_URL=... atau ganti nilai default di bawah ini
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static Future<void> initIfConfigured() async {
    if (!isConfigured) return;
    await Supabase.initialize(url: url, anonKey: anonKey);
  }

  static SupabaseClient? get clientOrNull =>
      isConfigured ? Supabase.instance.client : null;
}
