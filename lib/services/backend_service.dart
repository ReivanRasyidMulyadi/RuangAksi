import 'dart:typed_data';
import 'demo_session.dart';

/// Layanan backend terpusat RuangAksi.
/// Saat ini berjalan dengan state lokal (DemoSession) dan siap dihubungkan ke Firebase.
class BackendService {
  static Future<bool> signIn(String email, String password) async {
    return DemoSession.login(email, password);
  }

  static Future<String?> signUp({
    required String fullName,
    required String email,
    required String whatsapp,
    required String password,
  }) async {
    DemoSession.current = DemoAccount(
      name: fullName.trim(),
      email: email.trim(),
      phone: whatsapp.trim(),
      role: 'user',
    );
    return null;
  }

  static Future<bool> resetPassword(String email) async {
    return email.trim().isNotEmpty;
  }

  static Future<void> signOut() async {
    DemoSession.logout();
  }

  static Future<String?> uploadFileBytes({
    required String bucket,
    required String fileName,
    required Uint8List bytes,
  }) async {
    return '${DateTime.now().millisecondsSinceEpoch}_$fileName';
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
  }

  static Future<String?> signInWithGoogle() async {
    return 'Login Google siap dihubungkan ke Firebase Auth.';
  }

  static Future<List<Map<String, dynamic>>> fetchDonations() async {
    return DemoSession.localDonations;
  }

  static Future<List<Map<String, dynamic>>> fetchVolunteerRegistrations() async {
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
  }

  static Future<void> submitTransparencyReport({
    required String title,
    required String summary,
    required String reportDate,
  }) async {}

  static Future<void> updateStatus(String table, String id, String status) async {
    DemoSession.resolveModeration(table, id, status);
  }

  static Future<List<Map<String, dynamic>>> fetchModerationQueue(String table) async {
    if (table == 'campaigns') return List.from(DemoSession.moderationActions);
    if (table == 'donations') return List.from(DemoSession.moderationDonations);
    if (table == 'communities') return List.from(DemoSession.moderationCommunities);
    return [];
  }

  static List<Map<String, dynamic>> get defaultCampaigns =>
      List<Map<String, dynamic>>.from(DemoSession.localCampaigns);

  static Future<List<Map<String, dynamic>>> fetchCampaigns() async {
    return defaultCampaigns;
  }

  static Future<String?> generateProposalDraft(String keywords) async {
    return null;
  }
}
