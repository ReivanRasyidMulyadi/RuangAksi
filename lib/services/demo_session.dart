import 'dart:typed_data';

class DemoAccount {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role; // 'user' | 'admin' | 'moderator'
  final String domicile;
  final String address;
  final String bio;
  final String gender; // 'Perempuan' | 'Laki-laki' | ''
  final List<String> interests;

  const DemoAccount({
    this.uid = '',
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.domicile = '',
    this.address = '',
    this.bio = '',
    this.gender = '',
    this.interests = const [],
  });
}

class DemoSession {
  static const defaultGuest = DemoAccount(
    name: 'Pengguna RuangAksi',
    email: 'Belum masuk',
    phone: '-',
    role: 'user',
  );

  static DemoAccount current = defaultGuest;
  static Uint8List? avatarBytes;

  static final List<Map<String, dynamic>> localDonations = [];
  static final List<Map<String, dynamic>> localRegistrations = [];
  static final List<Map<String, dynamic>> localCampaigns = [];
  static final List<Map<String, dynamic>> moderationActions = [];
  static final List<Map<String, dynamic>> moderationDonations = [];
  static final List<Map<String, dynamic>> moderationCommunities = [];

  static Map<String, dynamic>? myCommunity;
  static Map<String, dynamic>? activeCampaign;
  static Map<String, dynamic>? activeModerationItem;
  static String? activeModerationId;
  static final Map<String, String> communityDraft = {};
  static final Map<String, dynamic> donationDraft = {};
  static final Map<String, dynamic> lastReport = {};

  static String get initials {
    final parts = current.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'RA';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static void resolveModeration(String table, String? id, String status) {
    final targetId = id ?? activeModerationId;
    if (table == 'campaigns' || table == 'actions') {
      final idx = targetId == null
          ? (moderationActions.isNotEmpty ? 0 : -1)
          : moderationActions.indexWhere(
              (e) => (e['id'] ?? e['action_id']).toString() == targetId);
      if (idx >= 0) {
        final item = moderationActions.removeAt(idx);
        if (status == 'active' || status == 'approved') {
          item['status'] = 'approved';
          localCampaigns.insert(0, item);
        }
      }
    } else if (table == 'donations') {
      if (targetId != null) {
        moderationDonations.removeWhere(
            (e) => (e['id'] ?? e['donation_id']).toString() == targetId);
      } else if (moderationDonations.isNotEmpty) {
        moderationDonations.removeAt(0);
      }
    } else if (table == 'communities') {
      if (targetId != null) {
        moderationCommunities.removeWhere(
            (e) => (e['id'] ?? e['community_id']).toString() == targetId);
      } else if (moderationCommunities.isNotEmpty) {
        moderationCommunities.removeAt(0);
      }
    }
    activeModerationId = null;
    activeModerationItem = null;
  }

  static void logout() {
    current = defaultGuest;
    avatarBytes = null;
    myCommunity = null;
    activeCampaign = null;
    activeModerationItem = null;
    activeModerationId = null;
    localDonations.clear();
    localRegistrations.clear();
    communityDraft.clear();
    donationDraft.clear();
    lastReport.clear();
  }
}
