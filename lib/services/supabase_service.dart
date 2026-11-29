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
    final refId = 'RA-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    DemoSession.localDonations.insert(0, {
      'id': refId,
      'title': 'Bantu Paket Sembako Keluarga Prasejahtera Pesisir',
      'organizer': 'Yayasan Lentera Asa',
      'amount': amount,
      'donation_type': donationType,
      'delivery_method': deliveryMethod,
      'items_summary': itemsSummary,
      'status': 'pending',
      'ref': refId,
      'time': 'Baru saja',
    });
    DemoSession.moderationDonations.insert(0, {
      'id': refId,
      'donor': isAnonymous ? 'Hamba Allah' : DemoSession.current.name,
      'program': 'Bantu Paket Sembako Keluarga Prasejahtera Pesisir',
      'method': donationType == 'goods'
          ? (deliveryMethod ?? 'Donasi Barang')
          : 'Transfer Manual',
      'amount': donationType == 'goods'
          ? (itemsSummary ?? 'Paket Barang')
          : 'Rp $amount',
      'status': 'pending',
    });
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
    DemoSession.localRegistrations.insert(0, {
      'title': 'Aksi Tanam 1.000 Mangrove & Bersih Pantai Muara',
      'organizer': 'Komunitas Hijau Lestari',
      'division': division,
      'schedule': 'Minggu, 18 Mei 2025 • 07.30 - 13.00 WIB',
      'location': 'Kawasan Ekowisata Mangrove PIK, Jakarta Utara',
      'status': 'pending',
    });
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

  static Future<void> updateProfile({
    required String fullName,
    required String whatsapp,
    required String domicile,
    required String bio,
    Uint8List? avatarBytes,
  }) async {
    DemoSession.current = DemoAccount(
      name: fullName,
      email: DemoSession.current.email,
      phone: whatsapp,
      role: DemoSession.current.role,
      domicile: domicile,
      bio: bio,
    );
    if (avatarBytes != null) DemoSession.avatarBytes = avatarBytes;
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      await client.from('profiles').upsert({
        'id': client.auth.currentUser!.id,
        'full_name': fullName,
        'email': DemoSession.current.email,
        'whatsapp': whatsapp,
        'domicile': domicile,
        'bio': bio,
      });
    } catch (_) {}
  }

  static Future<String?> signInWithGoogle() async {
    final client = _client;
    if (client == null) return 'Supabase belum dikonfigurasi';
    try {
      await client.auth.signInWithOAuth(OAuthProvider.google);
      return null;
    } catch (e) {
      return 'Login Google membutuhkan konfigurasi OAuth di Supabase Dashboard.';
    }
  }

  static Future<List<Map<String, dynamic>>> fetchDonations() async {
    final client = _client;
    if (client != null && client.auth.currentUser != null) {
      try {
        final rows = await client
            .from('donations')
            .select()
            .eq('donor_id', client.auth.currentUser!.id)
            .order('created_at', ascending: false);
        if (rows.isNotEmpty) return List<Map<String, dynamic>>.from(rows);
      } catch (_) {}
    }
    return DemoSession.localDonations;
  }

  static Future<List<Map<String, dynamic>>> fetchVolunteerRegistrations() async {
    final client = _client;
    if (client != null && client.auth.currentUser != null) {
      try {
        final rows = await client
            .from('volunteer_registrations')
            .select()
            .eq('user_id', client.auth.currentUser!.id)
            .order('created_at', ascending: false);
        if (rows.isNotEmpty) return List<Map<String, dynamic>>.from(rows);
      } catch (_) {}
    }
    return DemoSession.localRegistrations;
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
    final komId = 'KOM-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    DemoSession.moderationCommunities.insert(0, {
      'id': komId,
      'name': name,
      'loc': address,
      'pic': '${DemoSession.current.name} • Baru saja',
      'desc': description,
      'docs': ['KTP Ketua', 'Selfie KYC', 'Rekening $bankName'],
      'status': 'pending',
    });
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

  static Future<void> submitCampaign({
    required String type,
    required String title,
    required String description,
    int targetAmount = 0,
    int targetVolunteers = 0,
    String location = 'Indonesia',
    String eventDate = 'Segera',
  }) async {
    final aksId = 'AKS-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    DemoSession.moderationActions.insert(0, {
      'id': aksId,
      'type': type,
      'tag': type == 'donation' ? 'Kampanye Donasi' : 'Volunteer + Lapangan',
      'title': title,
      'organizer': DemoSession.current.name,
      'meta': type == 'donation'
          ? 'Target: Rp $targetAmount • $location'
          : 'Target: $targetVolunteers relawan • $location',
      'note': description,
      'sdg_tags': [type == 'donation' ? 'SDG 1' : 'SDG 13'],
      'target_amount': targetAmount,
      'collected_amount': 0,
      'target_volunteers': targetVolunteers,
      'registered_volunteers': 0,
      'event_date': eventDate,
      'location': location,
      'status': 'pending',
    });
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      await client.from('campaigns').insert({
        'type': type,
        'title': title,
        'sdg_tags': [type == 'donation' ? 'SDG 1' : 'SDG 13'],
        'target_amount': targetAmount,
        'collected_amount': 0,
        'target_volunteers': targetVolunteers,
        'location': location,
        'event_date': eventDate,
        'description': description,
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
    DemoSession.resolveModeration(table, id, status);
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    try {
      await client.from(table).update({'status': status}).eq('id', id);
    } catch (_) {}
  }

  static Future<List<Map<String, dynamic>>> fetchModerationQueue(String table) async {
    final client = _client;
    if (client != null && client.auth.currentUser != null) {
      try {
        final rows = await client
            .from(table)
            .select()
            .eq('status', 'pending')
            .order('created_at', ascending: false);
        if (rows.isNotEmpty) return List<Map<String, dynamic>>.from(rows);
      } catch (_) {}
    }
    if (table == 'campaigns') return List.from(DemoSession.moderationActions);
    if (table == 'donations') return List.from(DemoSession.moderationDonations);
    if (table == 'communities') return List.from(DemoSession.moderationCommunities);
    return [];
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

  static List<Map<String, dynamic>> get defaultCampaigns =>
      List<Map<String, dynamic>>.from(DemoSession.localCampaigns);

  static Future<List<Map<String, dynamic>>> fetchCampaigns() async {
    final client = _client;
    if (client != null) {
      try {
        final rows = await client
            .from('campaigns')
            .select()
            .eq('status', 'active')
            .order('created_at', ascending: false);
        if (rows.isNotEmpty) return List<Map<String, dynamic>>.from(rows);
      } catch (_) {}
    }
    return defaultCampaigns;
  }

  static Future<String?> generateProposalDraft(String keywords) async {
    final client = _client;
    if (client == null) return null;
    try {
      final res = await client.functions.invoke(
        'gemini-draft',
        body: {'keywords': keywords},
      );
      final data = res.data;
      if (data is Map && data['draft'] is String && (data['draft'] as String).isNotEmpty) {
        return data['draft'] as String;
      }
    } catch (_) {}
    return null;
  }
}
