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
  static const defaultGuest = DemoAccount(
    name: 'Pengguna RuangAksi',
    email: 'Belum masuk',
    phone: '-',
    role: 'user',
    domicile: 'Indonesia',
    bio: '',
  );

  static DemoAccount current = defaultGuest;
  static Uint8List? avatarBytes;

  static final List<Map<String, dynamic>> localDonations = [];

  static final List<Map<String, dynamic>> localRegistrations = [];

  static final List<Map<String, dynamic>> localCampaigns = [];

  static final List<Map<String, dynamic>> moderationActions = [];

  static final List<Map<String, dynamic>> moderationDonations = [];

  static final List<Map<String, dynamic>> moderationCommunities = [];

  static String? activeModerationId;
  static final Map<String, String> communityDraft = {};

  static void resolveModeration(String table, String? id, String status) {
    final targetId = id ?? activeModerationId;
    if (table == 'campaigns') {
      final idx = targetId == null
          ? (moderationActions.isNotEmpty ? 0 : -1)
          : moderationActions.indexWhere((e) => e['id'].toString() == targetId);
      if (idx >= 0) {
        final item = moderationActions.removeAt(idx);
        if (status == 'active' || status == 'approved') {
          item['status'] = 'approved';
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

  static void logout() {
    current = defaultGuest;
    avatarBytes = null;
  }
}
