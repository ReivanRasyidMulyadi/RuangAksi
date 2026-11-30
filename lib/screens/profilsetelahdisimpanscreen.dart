/// <code-connect file="Figma" node-id="2601-3367" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../widgets/profil_shared.dart';
import '../widgets/ruang_aksi_components.dart';

class ProfilSetelahDisimpanScreen extends StatelessWidget {
  const ProfilSetelahDisimpanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = DemoSession.current;
    final hasCommunity = DemoSession.myCommunity != null;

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
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFB7E4C7)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Color(0xFF356A3D)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Profil berhasil diperbarui!',
                            style: raFont(12.5, FontWeight.w700, const Color(0xFF1E4632))),
                        Text('Data profil dan preferensi relawanmu telah disimpan.',
                            style: raFont(11, FontWeight.w400, const Color(0xFF1E4632))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ProfileUserCard(
              location: user.domicile,
              bio: user.bio,
              tags: user.interests,
              onEdit: () => Navigator.of(context).pushNamed('/edit-profil-lengkap'),
            ),
            const SizedBox(height: 14),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Status Komunitas',
                      style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pushNamed(
                        hasCommunity
                            ? '/profil-komunitas-terverifikasi'
                            : '/daftarkan-komunitas-langkah1-profil',
                      ),
                      icon: Icon(
                        hasCommunity ? Icons.groups_outlined : Icons.add_circle_outline,
                        size: 17,
                      ),
                      label: Text(
                        hasCommunity ? 'Kelola Komunitas Saya' : 'Daftarkan Komunitas',
                        style: raFont(13, FontWeight.w700, Colors.white),
                      ),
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
            const SizedBox(height: 14),
            const ProfilePreferencesSection(),
          ],
        ),
      ),
    );
  }
}
