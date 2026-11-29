import 'dart:typed_data';

class DemoAccount {
  final String name;
  final String email;
  final String phone;
  final String role; // 'user' | 'moderator'
  final String domicile;
  final String bio;

  const DemoAccount({
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.domicile = 'Jakarta Utara, DKI Jakarta',
    this.bio = 'Aktif berkontribusi untuk pelestarian pesisir muara dan pendidikan adik-adik di daerah marjinal.',
  });
}

class DemoSession {
  static const demoUser = DemoAccount(
    name: 'Nadya Putri (Demo)',
    email: 'demo@ruangaksi.id',
    phone: '+62 812-9876-5432',
    role: 'user',
  );

  static const demoModerator = DemoAccount(
    name: 'Moderator RuangAksi (Demo)',
    email: 'moderator@ruangaksi.id',
    phone: '+62 811-0000-1234',
    role: 'moderator',
  );

  static DemoAccount current = demoUser;
  static Uint8List? avatarBytes;

  static final List<Map<String, dynamic>> localDonations = [
    {
      'title': 'Bantu Paket Sembako Keluarga Prasejahtera Pesisir',
      'organizer': 'Yayasan Lentera Asa',
      'amount': 50000,
      'donation_type': 'money',
      'status': 'verified',
      'ref': 'RA-DN-98421',
      'time': '18 Mei 2025 • 10:42 WIB',
    },
  ];

  static final List<Map<String, dynamic>> localRegistrations = [
    {
      'title': 'Aksi Tanam 1.000 Mangrove & Bersih Pantai Muara',
      'organizer': 'Komunitas Hijau Lestari',
      'division': 'Divisi Logistik',
      'schedule': 'Minggu, 18 Mei 2025 • 07.30 - 13.00 WIB',
      'location': 'Kawasan Ekowisata Mangrove PIK, Jakarta Utara',
      'status': 'accepted',
    },
  ];

  static final List<Map<String, dynamic>> localCampaigns = [
    {
      'id': '11111111-1111-1111-1111-111111111111',
      'type': 'donation',
      'title': 'Bantu Paket Sembako Keluarga Prasejahtera Pesisir',
      'organizer': 'Yayasan Lentera Asa',
      'sdg_tags': ['SDG 1'],
      'target_amount': 10000000,
      'collected_amount': 3500000,
      'event_date': '14 Hari Lagi',
      'location': 'Muara Gembong, Bekasi',
      'status': 'active',
    },
    {
      'id': '22222222-2222-2222-2222-222222222222',
      'type': 'volunteer',
      'title': 'Aksi Tanam 1.000 Mangrove & Bersih Pantai Muara',
      'organizer': 'Komunitas Hijau Lestari',
      'sdg_tags': ['SDG 13', 'SDG 15'],
      'target_volunteers': 30,
      'registered_volunteers': 15,
      'event_date': 'Sabtu, 28 Mar 2026 • 07:30 WIB',
      'location': 'Hutan Mangrove Ecomarine, Jakarta Utara',
      'status': 'active',
    },
  ];

  static final List<Map<String, dynamic>> moderationActions = [
    {
      'id': 'AKS-2025-0182',
      'type': 'volunteer',
      'tag': 'Volunteer + Lapangan',
      'title': 'Aksi Tanam 1.000 Mangrove & Konservasi Muara',
      'organizer': 'Komunitas Hijau Lestari',
      'meta': 'Target: 30 relawan • 15 Feb 2025 • Ekowisata Mangrove PIK',
      'note': 'Draf proposal diselaraskan dengan bantuan Gemini AI',
      'sdg_tags': ['SDG 13', 'SDG 15'],
      'target_volunteers': 30,
      'registered_volunteers': 0,
      'event_date': '15 Feb 2025',
      'location': 'Ekowisata Mangrove PIK',
      'status': 'pending',
    },
  ];

  static final List<Map<String, dynamic>> moderationDonations = [
    {
      'id': 'TRX-20250124-8891',
      'donor': 'Rian Ardiansyah (Publik)',
      'program': 'Aksi Tanam 1.000 Mangrove & Konservasi',
      'method': 'BCA Manual • Rek. 8820-192-11',
      'amount': 'Rp 250.000',
      'status': 'pending',
    },
  ];

  static final List<Map<String, dynamic>> moderationCommunities = [
    {
      'id': 'KOM-2025-001',
      'name': 'Yayasan Bahari Lestari',
      'loc': 'Jakarta Utara, DKI Jakarta',
      'pic': 'Budi Santoso (Ketua) • 24 Jan 2025',
      'desc': 'Fokus pada konservasi mangrove dan pemberdayaan nelayan pesisir Teluk Jakarta.',
      'docs': ['KTP Ketua', 'Akta Kemenkumham', 'Rekening Bank Yayasan'],
      'status': 'pending',
    },
  ];

  static String? activeModerationId;

  static void resolveModeration(String table, String? id, String status) {
    final targetId = id ?? activeModerationId;
    if (table == 'campaigns') {
      final idx = targetId == null
          ? (moderationActions.isNotEmpty ? 0 : -1)
          : moderationActions.indexWhere((e) => e['id'].toString() == targetId);
      if (idx >= 0) {
        final item = moderationActions.removeAt(idx);
        if (status == 'active' || status == 'approved') {
          item['status'] = 'active';
          localCampaigns.insert(0, item);
        }
      }
    } else if (table == 'donations') {
      if (targetId != null) {
        moderationDonations.removeWhere((e) => e['id'].toString() == targetId);
      } else if (moderationDonations.isNotEmpty) {
        moderationDonations.removeAt(0);
      }
    } else if (table == 'communities') {
      if (targetId != null) {
        moderationCommunities.removeWhere((e) => e['id'].toString() == targetId);
      } else if (moderationCommunities.isNotEmpty) {
        moderationCommunities.removeAt(0);
      }
    }
    activeModerationId = null;
  }

  static bool login(String email, String password) {
    final normalized = email.trim().toLowerCase();
    if (password != 'demo1234') return false;
    if (normalized == demoUser.email) {
      current = demoUser;
      return true;
    }
    if (normalized == demoModerator.email) {
      current = demoModerator;
      return true;
    }
    return false;
  }

  static void loginAsDemoUser() {
    current = demoUser;
  }

  static void loginAsDemoModerator() {
    current = demoModerator;
  }

  static void logout() {
    current = demoUser;
  }
}
