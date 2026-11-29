/// <code-connect file="Figma" node-id="2601-3905" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/profil_shared.dart';
import '../widgets/ruang_aksi_components.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  int _statusTab = 0;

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
        title: Row(
          children: [
            const Icon(Icons.person_outline, size: 20, color: Color(0xFF356A3D)),
            const SizedBox(width: 8),
            Text('Profil', style: raFont(16, FontWeight.w700, DesignTokens.textPrimary)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _showSettingsSheet(context),
            icon: const Icon(Icons.settings_outlined, color: DesignTokens.textPrimary),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ProfileUserCard(
              onEdit: () => Navigator.of(context).pushNamed('/edit-profil-lengkap'),
            ),
            const SizedBox(height: 14),
            _buildCommunityStatusCard(context),
            const SizedBox(height: 14),
            const ProfilePreferencesSection(),
            const SizedBox(height: 16),
            Text('RuangAksi Indonesia • v2.4.0',
                style: raFont(11, FontWeight.w600, DesignTokens.textSecondary)),
            Text('Wadah Aksi Relawan & Kebaikan Terverifikasi',
                style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
          ],
        ),
      ),
    );
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Pengaturan Akun',
                style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: Color(0xFF356A3D)),
              title: Text('Edit Profil Lengkap',
                  style: raFont(13.5, FontWeight.w600, DesignTokens.textPrimary)),
              onTap: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pushNamed('/edit-profil-lengkap');
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline, color: Color(0xFF356A3D)),
              title: Text('Tentang RuangAksi',
                  style: raFont(13.5, FontWeight.w600, DesignTokens.textPrimary)),
              subtitle: Text('Versi 2.4.0 • Platform Aksi Sosial',
                  style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary)),
              onTap: () => Navigator.of(ctx).pop(),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: Text('Keluar ke Halaman Login',
                  style: raFont(13.5, FontWeight.w600, Colors.redAccent)),
              onTap: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/autentikasi-masuk-akun',
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommunityStatusCard(BuildContext context) {
    final tabs = const ['Belum Ada', 'Menunggu', 'Terverifikasi', 'Perbaikan'];
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Status Komunitas',
              style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
          Text('Kelola atau ajukan penggalangan dana & open recruitment relawan',
              style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(tabs.length, (i) {
                final active = _statusTab == i;
                return GestureDetector(
                  onTap: () {
                    setState(() => _statusTab = i);
                    if (i == 2) {
                      Navigator.of(context)
                          .pushNamed('/profil-komunitas-terverifikasi');
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFF356A3D) : DesignTokens.background,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      tabs[i],
                      style: raFont(11, FontWeight.w600,
                          active ? Colors.white : DesignTokens.textSecondary),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text('Ingin Menggerakkan Aksi Sosial?',
                    style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                const SizedBox(height: 4),
                Text(
                  'Daftarkan organisasimu untuk menggalang donasi dana, menyalurkan bantuan logistik, dan merekrut relawan berdedikasi secara transparan.',
                  textAlign: TextAlign.center,
                  style: raFont(11, FontWeight.w400, DesignTokens.textSecondary),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context)
                        .pushNamed('/daftarkan-komunitas-langkah1-profil'),
                    icon: const Icon(Icons.add_circle_outline, size: 17),
                    label: Text('Daftarkan Komunitas',
                        style: raFont(13, FontWeight.w700, Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF356A3D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
