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
