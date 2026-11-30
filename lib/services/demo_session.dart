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

  static final List<Map<String, dynamic>> localDonations = [];

  static final List<Map<String, dynamic>> localRegistrations = [];

  static final List<Map<String, dynamic>> localCampaigns = [];

  static final List<Map<String, dynamic>> moderationActions = [];

  static final List<Map<String, dynamic>> moderationDonations = [];

  static final List<Map<String, dynamic>> moderationCommunities = [];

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
