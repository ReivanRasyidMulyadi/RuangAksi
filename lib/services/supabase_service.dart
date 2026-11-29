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
      return DemoSession.login(email, password);
    }
  }

  static Future<String?> signUp({
    required String fullName,
    required String email,
    required String whatsapp,
    required String password,
  }) async {
    final client = _client;
    if (client == null) return null;
    try {
      final res = await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName.trim(), 'whatsapp': whatsapp.trim()},
      );
      if (res.user != null) {
        try {
          await client.from('profiles').upsert({
            'id': res.user!.id,
            'full_name': fullName.trim(),
            'email': email.trim(),
            'whatsapp': whatsapp.trim(),
          });
        } catch (_) {}
      }
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Gagal mendaftar: $e';
    }
  }

  static Future<bool> resetPassword(String email) async {
    final client = _client;
    if (client == null || email.trim().isEmpty) return false;
    try {
      await client.auth.resetPasswordForEmail(email.trim());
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
    try {
      final path = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      await client.storage.from(bucket).uploadBinary(path, bytes);
      return path;
    } catch (_) {
      return null;
    }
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
    try {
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
    } catch (_) {}
  }

  static Future<void> registerVolunteer({
    required String division,
    required String whatsapp,
    required String motivation,
  }) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      await client.from('volunteer_registrations').insert({
        'user_id': client.auth.currentUser!.id,
        'division': division,
        'whatsapp': whatsapp,
        'motivation': motivation,
        'status': 'pending',
      });
    } catch (_) {}
  }

  static Future<void> submitCommunity({
    required String name,
    required String category,
    required String description,
    required String whatsappAdmin,
    required String address,
    required String bankName,
    required String bankAccount,
    required String bankOwner,
  }) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      await client.from('communities').insert({
        'owner_id': client.auth.currentUser!.id,
        'name': name,
        'category': category,
        'description': description,
        'whatsapp_admin': whatsappAdmin,
        'address': address,
        'bank_name': bankName,
        'bank_account': bankAccount,
        'bank_owner': bankOwner,
        'status': 'pending',
      });
    } catch (_) {}
  }

  static Future<void> submitTransparencyReport({
    required String title,
    required String summary,
    required String reportDate,
  }) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      await client.from('transparency_reports').insert({
        'title': title,
        'summary': summary,
        'report_date': reportDate,
      });
    } catch (_) {}
  }

  static Future<void> updateStatus(String table, String id, String status) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      await client.from(table).update({'status': status}).eq('id', id);
    } catch (_) {}
  }

  static Future<List<Map<String, dynamic>>> fetchTable(String table) async {
    final client = _client;
    if (client == null) return [];
    try {
      final rows = await client.from(table).select().limit(20);
      return List<Map<String, dynamic>>.from(rows);
    } catch (_) {
      return [];
    }
  }
}
