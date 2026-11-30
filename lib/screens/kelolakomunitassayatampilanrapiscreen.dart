/// <code-connect file="Figma" node-id="2601-4859" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class KelolaKomunitasSayaTampilanRapiScreen extends StatefulWidget {
  const KelolaKomunitasSayaTampilanRapiScreen({super.key});

  @override
  State<KelolaKomunitasSayaTampilanRapiScreen> createState() =>
      _KelolaKomunitasSayaTampilanRapiScreenState();
}

class _KelolaKomunitasSayaTampilanRapiScreenState
    extends State<KelolaKomunitasSayaTampilanRapiScreen> {
  int _filterIdx = 0;
  final _filters = const ['Semua', 'Aktif', 'Menunggu', 'Perlu Revisi'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Kelola Komunitas'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context)
            .pushNamed('/buat-pengajuan-aksi-kegiatan-volunteer'),
        backgroundColor: const Color(0xFF356A3D),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('Buat Aksi', style: raFont(13, FontWeight.w700, Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCommunityBanner(context),
            const SizedBox(height: 12),
            _buildStatsRow(),
            const SizedBox(height: 16),
            Text('Operasional Komunitas',
                style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
            const SizedBox(height: 8),
            _opTile(
              Icons.inventory_2_outlined,
              'Konfirmasi Donasi Baru',
              '4 Menunggu',
              '4 paket logistik & donasi butuh verifikasi foto',
              const Color(0xFFB45309),
              () => Navigator.of(context)
                  .pushNamed('/kelola-kontribusi-tab-donasi-barang'),
            ),
            const SizedBox(height: 8),
            _opTile(
              Icons.group_add_outlined,
              'Seleksi Calon Relawan',
              '8 Baru',
              '8 pendaftar baru masuk di Aksi Tanam 1.000 Mangrove',
              const Color(0xFF356A3D),
              () => Navigator.of(context)
                  .pushNamed('/kelola-kontribusi-tab-pendaftar-relawan'),
            ),
            const SizedBox(height: 8),
            _opTile(
              Icons.assignment_outlined,
              'Unggah Laporan (LPJ)',
              'H-5 Deadline',
              'Batas 21 Mei untuk kampanye "Bibit Mangrove Muara"',
              DesignTokens.error,
              () => Navigator.of(context)
                  .pushNamed('/unggah-laporan-transparansi'),
            ),
            const SizedBox(height: 16),
            Text('Daftar Aksi Komunitas',
                style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_filters.length, (i) {
                  final active = _filterIdx == i;
                  return GestureDetector(
                    onTap: () => setState(() => _filterIdx = i),
                    child: Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: active ? const Color(0xFF356A3D) : Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                            color: active ? const Color(0xFF356A3D) : const Color(0xFFE2E8F0)),
                      ),
                      child: Text(_filters[i],
                          style: raFont(11, FontWeight.w600,
                              active ? Colors.white : DesignTokens.textSecondary)),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'Belum ada aksi komunitas terdaftar.',
                    style: raFont(12.5, FontWeight.w500, DesignTokens.textSecondary),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommunityBanner(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: Color(0xFFECFDF3),
                child: Icon(Icons.eco, color: Color(0xFF356A3D)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Komunitas Hijau Lestari',
                        style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
                    Text('Terverifikasi • Lingkungan & SDG 13',
                        style: raFont(11, FontWeight.w600, const Color(0xFF356A3D))),
                    Text('245 Relawan • 8 Aksi Terlaksana',
                        style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Akses Admin Penuh',
                  style: raFont(11, FontWeight.w600, DesignTokens.textSecondary)),
              InkWell(
                onTap: () => Navigator.of(context)
                    .pushNamed('/profil-komunitas-terverifikasi'),
                child: Text('Lihat Profil Publik ↗',
                    style: raFont(11.5, FontWeight.w700, const Color(0xFF356A3D))),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _statBox('Aksi Aktif', '3', '2 Relawan + 1 Donasi'),
        const SizedBox(width: 8),
        _statBox('Menunggu', '7', 'Perlu Verifikasi'),
        const SizedBox(width: 8),
        _statBox('Pendaftar', '12', 'Relawan Seleksi'),
      ],
    );
  }

  Widget _statBox(String label, String count, String sub) {
    return Expanded(
      child: SectionCard(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: raFont(10.5, FontWeight.w600, DesignTokens.textSecondary)),
            Text(count, style: raFont(18, FontWeight.w700, DesignTokens.textPrimary)),
            Text(sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: raFont(9.5, FontWeight.w500, const Color(0xFF356A3D))),
          ],
        ),
      ),
    );
  }

  Widget _opTile(IconData icon, String title, String badge, String sub,
      Color badgeColor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SectionCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: badgeColor.withOpacity(0.12),
              child: Icon(icon, size: 18, color: badgeColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(title,
                          style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
                      Text(badge, style: raFont(10.5, FontWeight.w700, badgeColor)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(sub, style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveActionCard(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Volunteer • Lapangan',
                  style: raFont(11, FontWeight.w600, DesignTokens.textSecondary)),
              Text('• Aktif',
                  style: raFont(11, FontWeight.w700, const Color(0xFF356A3D))),
            ],
          ),
          const SizedBox(height: 6),
          Text('Aksi Tanam 1.000 Mangrove & Bersih Pantai Muara',
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Pendaftar Terkonfirmasi',
                  style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
              Text('24 / 30 Kuota',
                  style: raFont(12, FontWeight.w700, const Color(0xFF356A3D))),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context)
                      .pushNamed('/kelola-kontribusi-tab-pendaftar-relawan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF356A3D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  child: Text('Kelola Relawan (24)',
                      style: raFont(11.5, FontWeight.w600, Colors.white)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: _showBroadcastDialog,
                  child: Text('Kirim Broadcast',
                      style: raFont(11.5, FontWeight.w600, DesignTokens.textPrimary)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showBroadcastDialog() {
    final msgCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Kirim Broadcast Relawan',
            style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pesan akan dikirim ke 24 relawan terkonfirmasi.',
                style: raFont(12, FontWeight.w400, DesignTokens.textSecondary)),
            const SizedBox(height: 10),
            TextField(
              controller: msgCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Contoh: Jangan lupa bawa botol minum & topi besok pagi!',
                hintStyle: raFont(12, FontWeight.w400, DesignTokens.textSecondary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = msgCtrl.text.trim();
              Navigator.of(ctx).pop();
              if (text.isNotEmpty && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Broadcast terkirim ke 24 relawan!'),
                    backgroundColor: Color(0xFF356A3D),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF356A3D),
              foregroundColor: Colors.white,
            ),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
  }

}
