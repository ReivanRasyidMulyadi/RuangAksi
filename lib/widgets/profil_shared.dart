import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/supabase_service.dart';
import 'ruang_aksi_components.dart';

class ProfileUserCard extends StatelessWidget {
  final String? location;
  final String? bio;
  final List<String> tags;
  final List<Widget> roleBadges;
  final VoidCallback onEdit;

  const ProfileUserCard({
    super.key,
    this.location,
    this.bio,
    this.tags = const [],
    this.roleBadges = const [],
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFFECFDF3),
                backgroundImage: DemoSession.avatarBytes != null
                    ? MemoryImage(DemoSession.avatarBytes!)
                    : null,
                child: DemoSession.avatarBytes == null
                    ? const Text('NP',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF356A3D)))
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(DemoSession.current.name,
                            style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
                        const SizedBox(width: 4),
                        const Icon(Icons.verified, size: 15, color: Color(0xFF0284C7)),
                      ],
                    ),
                    Text(DemoSession.current.email,
                        style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary)),
                    Text(DemoSession.current.phone,
                        style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary)),
                    if (location != null)
                      Text(location!,
                          style: raFont(11, FontWeight.w500, const Color(0xFF356A3D))),
                  ],
                ),
              ),
            ],
          ),
          if (roleBadges.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: roleBadges),
          ],
          if (bio != null) ...[
            const SizedBox(height: 10),
            Text(bio!,
                style: raFont(12, FontWeight.w400, DesignTokens.textSecondary, height: 1.4)),
          ],
          if (tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: tags
                  .map((t) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF3),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(t,
                            style: raFont(10.5, FontWeight.w600, const Color(0xFF356A3D))),
                      ))
                  .toList(),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _stat('12', 'Aksi Diikuti'),
                _divider(),
                _stat('450K', 'Donasi (Rp)'),
                _divider(),
                _stat('4', 'Sertifikat'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: Text('Edit Profil Lengkap',
                  style: raFont(12.5, FontWeight.w600, DesignTokens.textPrimary)),
              style: OutlinedButton.styleFrom(
                foregroundColor: DesignTokens.textPrimary,
                side: const BorderSide(color: Color(0xFFDDE3EC)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String val, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(val, style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
          Text(label, style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 28, color: const Color(0xFFE2E8F0));
}

class ProfilePreferencesSection extends StatelessWidget {
  final bool includeCommunitySettings;

  const ProfilePreferencesSection({super.key, this.includeCommunitySettings = false});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: Text(
              includeCommunitySettings ? 'PENGATURAN AKUN & LEMBAGA' : 'PREFERENSI & AKUN',
              style: raFont(10.5, FontWeight.w700, DesignTokens.textSecondary),
            ),
          ),
          if (includeCommunitySettings) ...[
            _menuTile(Icons.account_balance_outlined, 'Pengaturan Komunitas & Legalitas',
                'SK Komunitas, rekening yayasan, dan kurator', () {}),
            const Divider(height: 1),
          ],
          _menuTile(Icons.lock_outline_rounded, 'Pengaturan Akun & Keamanan',
              'PIN, Kata Sandi, 2-Factor', () {}),
          const Divider(height: 1),
          _menuTile(Icons.receipt_long_outlined, 'Riwayat Transaksi & Kwitansi Pajak',
              'Bukti donasi digital resmi', () {}),
          const Divider(height: 1),
          _menuTile(Icons.help_outline_rounded, 'Pusat Bantuan & Tanya RuangAksi',
              'FAQ & Layanan Relawan Siaga', () {}),
          const Divider(height: 1),
          _menuTile(Icons.description_outlined, 'Syarat, Ketentuan & Privasi',
              'Pedoman integritas komunitas', () {}),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: DesignTokens.error, size: 20),
            title: Text('Keluar dari Akun',
                style: raFont(13, FontWeight.w600, DesignTokens.error)),
            trailing: const Icon(Icons.chevron_right, size: 18, color: DesignTokens.error),
            onTap: () async {
              await SupabaseService.signOut();
              if (context.mounted) {
                Navigator.of(context)
                    .pushReplacementNamed('/autentikasi-masuk-akun');
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _menuTile(IconData icon, String title, String sub, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, size: 20, color: DesignTokens.textPrimary),
      title: Text(title, style: raFont(13, FontWeight.w600, DesignTokens.textPrimary)),
      subtitle: Text(sub, style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
      trailing: const Icon(Icons.chevron_right, size: 18, color: DesignTokens.textSecondary),
      onTap: onTap,
    );
  }
}
