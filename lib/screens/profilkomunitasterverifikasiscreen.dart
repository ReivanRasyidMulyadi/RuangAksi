/// <code-connect file="Figma" node-id="2601-3594" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/profil_shared.dart';
import '../widgets/ruang_aksi_components.dart';

class ProfilKomunitasTerverifikasiScreen extends StatelessWidget {
  const ProfilKomunitasTerverifikasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      bottomNavigationBar: const RuangAksiBottomNav(currentIndex: 2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Profil', style: raFont(16, FontWeight.w700, DesignTokens.textPrimary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ProfileUserCard(
              location: 'Jakarta Utara, DKI Jakarta',
              bio: 'Aktif berkontribusi untuk pelestarian pesisir muara dan pendidikan adik-adik di daerah marjinal pesisir Jakarta.',
              roleBadges: [
                _roleChip('Admin Komunitas', const Color(0xFFECFDF3), const Color(0xFF356A3D)),
                _roleChip('Relawan Aktif', const Color(0xFFE0F2FE), const Color(0xFF0369A1)),
                _roleChip('SDG 13 & 14', const Color(0xFFFFF4E5), const Color(0xFFB45309)),
              ],
              onEdit: () => Navigator.of(context).pushNamed('/edit-profil-lengkap'),
            ),
            const SizedBox(height: 14),
            _buildMyCommunityCard(context),
            const SizedBox(height: 14),
            _buildActivityNotifications(),
            const SizedBox(height: 14),
            const ProfilePreferencesSection(includeCommunitySettings: true),
          ],
        ),
      ),
    );
  }

  Widget _roleChip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: raFont(10.5, FontWeight.w700, fg)),
    );
  }

  Widget _buildMyCommunityCard(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Komunitas Saya',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              _roleChip('Terverifikasi', const Color(0xFFE0F2FE), const Color(0xFF0369A1)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xFFECFDF3),
                child: Icon(Icons.eco, color: Color(0xFF356A3D)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Komunitas Hijau Lestari',
                        style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                    Text('Lingkungan & SDG 13 • Jakarta Utara\n245 Relawan Bergabung • 8 Aksi Terlaksana',
                        style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _miniMetric('Total Dana Terkumpul', 'Rp 48.500.000'),
              const SizedBox(width: 8),
              _miniMetric('Logistik Tersalurkan', '1.240 kg'),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context)
                  .pushNamed('/kelola-komunitas-saya-tampilan-rapi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('Kelola Komunitas Saya →',
                  style: raFont(13, FontWeight.w700, Colors.white)),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context)
                  .pushNamed('/buat-pengajuan-aksi-kegiatan-volunteer'),
              icon: const Icon(Icons.add_circle_outline, size: 16),
              label: Text('Buat Aksi Baru',
                  style: raFont(12.5, FontWeight.w600, DesignTokens.textPrimary)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniMetric(String label, String val) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: DesignTokens.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: raFont(10, FontWeight.w500, DesignTokens.textSecondary)),
            Text(val, style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityNotifications() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Aktivitas Komunitas',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              Text('2 Perhatian',
                  style: raFont(11, FontWeight.w700, const Color(0xFFD97706))),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.group_add_outlined, color: Color(0xFFB45309)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('3 Pendaftaran Relawan pada aksi "Tanam Mangrove Muara"',
                      style: raFont(11.5, FontWeight.w600, DesignTokens.textPrimary)),
                ),
                Text('Tinjau Sekarang →',
                    style: raFont(11, FontWeight.w700, const Color(0xFFB45309))),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.assignment_late_outlined, color: DesignTokens.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Laporan Pertanggungjawaban (5 Hari Tersisa)',
                      style: raFont(11.5, FontWeight.w600, DesignTokens.textPrimary)),
                ),
                Text('Unggah Dokumen →',
                    style: raFont(11, FontWeight.w700, DesignTokens.error)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
