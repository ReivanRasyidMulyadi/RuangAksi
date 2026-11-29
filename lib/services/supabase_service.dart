import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import 'demo_session.dart';

class SupabaseService {
  static SupabaseClient? get _client => SupabaseConfig.clientOrNull;

  static Future<bool> signIn(String email, String password) async {
    final client = _client;
    if (client == null) {
      return DemoSession.login(email, password);
    }
    try {
      final res = await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      if (res.user != null) {
        DemoSession.current = DemoAccount(
          name: res.user!.userMetadata?['full_name']?.toString() ?? 'Pengguna RuangAksi',
          email: res.user!.email ?? email,
          phone: res.user!.userMetadata?['whatsapp']?.toString() ?? '-',
          role: res.user!.userMetadata?['role']?.toString() ?? 'user',
        );
        return true;
      }
      return false;
    } catch (_) {
      // Fallback ke akun demo lokal bila kredensial cocok dengan akun demo
      return DemoSession.login(email, password);
    }
  }

  static Future<bool> signUp({
    required String fullName,
    required String email,
    required String whatsapp,
    required String password,
  }) async {
    final client = _client;
    if (client == null) return true;
    try {
      await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName.trim(), 'whatsapp': whatsapp.trim()},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> signOut() async {
    DemoSession.logout();
    final client = _client;
    if (client != null) {
      await client.auth.signOut();
    }
  }

  static Future<String?> uploadFileBytes({
    required String bucket,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final client = _client;
    if (client == null) return null;
    final path = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
    await client.storage.from(bucket).uploadBinary(path, bytes);
    return path;
  }

  static Future<void> submitDonation({
    required String donationType,
    int amount = 0,
    String? deliveryMethod,
    String? itemsSummary,
    String? proofUrl,
    bool isAnonymous = false,
  }) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    await client.from('donations').insert({
      'donor_id': client.auth.currentUser!.id,
      'donation_type': donationType,
      'amount': amount,
      'delivery_method': deliveryMethod,
      'items_summary': itemsSummary,
      'proof_url': proofUrl,
      'is_anonymous': isAnonymous,
      'status': 'pending',
    });
  }

  static Future<void> registerVolunteer({
    required String division,
    required String whatsapp,
    required String motivation,
  }) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    await client.from('volunteer_registrations').insert({
      'user_id': client.auth.currentUser!.id,
      'division': division,
      'whatsapp': whatsapp,
      'motivation': motivation,
      'status': 'pending',
    });
  }
}
