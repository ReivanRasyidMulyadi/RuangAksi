import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // Isi lewat --dart-define=SUPABASE_URL=... dan SUPABASE_ANON_KEY=...
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://fpmnjqkzevrjlganvayc.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZwbW5qcWt6ZXZyamxnYW52YXljIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTU3MDQxODAsImV4cCI6MjExMTI4MDE4MH0.5uY2A00VUiTyGqyU5TfGCsP-dX3soqdJe8xard4F63s',
  );

  static bool _initialized = false;

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  static Future<void> initIfConfigured() async {
    if (!isConfigured || _initialized) return;
    await Supabase.initialize(url: url, anonKey: publishableKey);
    _initialized = true;
  }

  static SupabaseClient? get clientOrNull {
    if (!isConfigured || !_initialized) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
}
