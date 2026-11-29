/// <code-connect file="Figma" node-id="2601-981" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class DetailKegiatanVolunteerScreen extends StatefulWidget {
  const DetailKegiatanVolunteerScreen({super.key});

  @override
  State<DetailKegiatanVolunteerScreen> createState() =>
      _DetailKegiatanVolunteerScreenState();
}

class _DetailKegiatanVolunteerScreenState
    extends State<DetailKegiatanVolunteerScreen> {
  int _activeTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Detail Kegiatan'),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFECEFF3))),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.flag_outlined, color: Color(0xFFD97706)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pushNamed('/daftar-relawan'),
                    icon: const Icon(Icons.groups_rounded, size: 18),
                    label: Text('Daftar Jadi Relawan',
                        style: raFont(14, FontWeight.w700, Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF356A3D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBanner(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSdgTags(),
                  const SizedBox(height: 8),
                  Text(
                    'Aksi Tanam 1.000 Mangrove & Bersih Pantai Muara',
                    style: raFont(18, FontWeight.w700, DesignTokens.textPrimary, height: 1.3),
                  ),
                  const SizedBox(height: 12),
                  _buildOrganizerCard(),
                  const SizedBox(height: 12),
                  _buildScheduleLocationCard(),
                  const SizedBox(height: 12),
                  _buildQuotaCard(),
                  const SizedBox(height: 14),
                  _buildDivisionsCard(),
                  const SizedBox(height: 14),
                  _buildTabs(),
                  const SizedBox(height: 14),
                  if (_activeTab == 0) ...[
                    _buildNarrativeCard(),
                    const SizedBox(height: 12),
                    _buildCriteriaCard(),
                    const SizedBox(height: 12),
                    _buildFacilitiesCard(),
                    const SizedBox(height: 12),
                    _buildMapCard(),
                  ] else
                    const SectionCard(
                      child: Text(
                        'Kabar Terbaru (2): Titik kumpul berada di Pintu Masuk Utama TWA Angke Kapuk pukul 07.30 WIB.',
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOrganizerProfile(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(0xFFECFDF3),
                  child: Icon(Icons.eco, color: Color(0xFF356A3D), size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Komunitas Hijau Lestari',
                              style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
                          const SizedBox(width: 4),
                          const Icon(Icons.verified, size: 16, color: Color(0xFF0284C7)),
                        ],
                      ),
                      Text('Terverifikasi • Jakarta Utara',
                          style: raFont(12, FontWeight.w500, DesignTokens.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Komunitas relawan lingkungan pesisir yang fokus pada rehabilitasi mangrove, edukasi iklim, dan aksi bersih pantai sejak 2023.',
              style: raFont(12.5, FontWeight.w400, DesignTokens.textPrimary),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(children: [
                  Text('14', style: raFont(16, FontWeight.w700, const Color(0xFF356A3D))),
                  Text('Aksi Selesai', style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                ]),
                Column(children: [
                  Text('420+', style: raFont(16, FontWeight.w700, const Color(0xFF356A3D))),
                  Text('Relawan', style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                ]),
                Column(children: [
                  Text('4.9', style: raFont(16, FontWeight.w700, const Color(0xFF356A3D))),
                  Text('Rating', style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                ]),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF356A3D),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Tutup'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3D7A5A), Color(0xFF1E4632)],
        ),
      ),
      child: Stack(
        children: [
          const Center(child: Icon(Icons.park_rounded, size: 64, color: Colors.white38)),
          Positioned(
            left: 14,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF356A3D),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.verified, size: 13, color: Colors.white),
                  const SizedBox(width: 5),
                  Text('Aksi Lapangan Terverifikasi',
                      style: raFont(11, FontWeight.w600, Colors.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSdgTags() {
    return Row(
      children: [
        _tag('SDG 13: Iklim', const Color(0xFFFFF4E5), const Color(0xFFB45309)),
        const SizedBox(width: 6),
        _tag('SDG 15: Ekosistem Daratan', const Color(0xFFECFDF3), const Color(0xFF356A3D)),
      ],
    );
  }

  Widget _tag(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: raFont(10.5, FontWeight.w700, fg)),
    );
  }

  Widget _buildOrganizerCard() {
    return SectionCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFFECFDF3),
            child: Icon(Icons.eco, color: Color(0xFF356A3D), size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Komunitas Hijau Lestari',
                        style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                    const SizedBox(width: 4),
                    const Icon(Icons.verified, size: 14, color: Color(0xFF0284C7)),
                  ],
                ),
                Text('Aktif 3 tahun • Jakarta Utara',
                    style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => _showOrganizerProfile(context),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              side: const BorderSide(color: Color(0xFFDDE3EC)),
            ),
            child: Text('Profil', style: raFont(11.5, FontWeight.w600, DesignTokens.textPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleLocationCard() {
    return SectionCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 18, color: Color(0xFF356A3D)),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tanggal & Waktu',
                      style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
                  Text('Minggu, 18 Mei 2025 • 07:30 - 13:00 WIB (5.5 Jam)',
                      style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                ],
              ),
            ],
          ),
          const Divider(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_outlined, size: 18, color: Color(0xFF356A3D)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Lokasi Titik Kumpul',
                        style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
                    Text('Kawasan Ekowisata Mangrove PIK',
                        style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
                    Text('Kamal Muara, Penjaringan, Jakarta Utara, DKI Jakarta',
                        style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuotaCard() {
    return SectionCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sisa Kuota: 12 Relawan',
                  style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
              Text('Segera Ditutup',
                  style: raFont(11, FontWeight.w700, const Color(0xFFD97706))),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(
              value: 0.6,
              minHeight: 7,
              backgroundColor: Color(0xFFE5E7EB),
              color: Color(0xFF356A3D),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('18 Relawan Terdaftar',
                  style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
              Text('Target: 30 Relawan',
                  style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivisionsCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Divisi yang Dibutuhkan',
                  style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
              Text('Pilih peran aksi',
                  style: raFont(11, FontWeight.w600, const Color(0xFF356A3D))),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 2.1,
            children: [
              _divTile('Dokumentasi', 'Sisa 3', 'Foto & video konten reel', true),
              _divTile('Logistik', 'Sisa 4', 'Bibit, pasak & perkakas', true),
              _divTile('Konsumsi & P3K', 'Sisa 5', 'Distribusi ransum & medis', true),
              _divTile('Fasilitator', 'Penuh', 'Pemandu briefing regu', false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divTile(String name, String quota, String desc, bool open) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: open ? DesignTokens.background : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
              Text(quota,
                  style: raFont(10, FontWeight.w700,
                      open ? const Color(0xFF356A3D) : DesignTokens.textSecondary)),
            ],
          ),
          const SizedBox(height: 2),
          Text(desc,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: raFont(10, FontWeight.w400, DesignTokens.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Row(
      children: [
        _tab(0, 'Deskripsi'),
        const SizedBox(width: 8),
        _tab(1, 'Kabar & Update (2)'),
      ],
    );
  }

  Widget _tab(int i, String title) {
    final active = _activeTab == i;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = i),
        child: Container(
          height: 38,
          decoration: BoxDecoration(
            color: active ? Colors.white : const Color(0xFFEFF1F4),
            borderRadius: BorderRadius.circular(10),
            border: active ? Border.all(color: const Color(0xFF356A3D)) : null,
          ),
          alignment: Alignment.center,
          child: Text(title,
              style: raFont(12, FontWeight.w700,
                  active ? const Color(0xFF356A3D) : DesignTokens.textSecondary)),
        ),
      ),
    );
  }

  Widget _buildNarrativeCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Latar Belakang & Dampak Aksi',
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 6),
          Text(
            'Wilayah pesisir Muara Angke dan Kamal Muara terus mengalami ancaman abrasi hingga 1.2 meter per tahun. Penanaman 1.000 bibit mangrove Rhizophora mucronata bertujuan mengembalikan habitat kepiting bakau dan memulihkan benteng alami pencegah rob.',
            style: raFont(12, FontWeight.w400, DesignTokens.textSecondary, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildCriteriaCard() {
    final items = [
      'Berusia minimal 17 tahun dan sehat jasmani.',
      'Bersedia hadir tepat waktu pukul 07.30 WIB di titik kumpul PIK.',
      'Wajib membawa tumbler pribadi dan 1 set pakaian ganti.',
      'Berjiwa kooperatif, ramah, dan siap basah/berlumpur di alam.',
    ];
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Kriteria & Persyaratan',
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 8),
          ...items.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline,
                        size: 16, color: Color(0xFF356A3D)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(e,
                            style: raFont(12, FontWeight.w400, DesignTokens.textSecondary))),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildFacilitiesCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fasilitas yang Didapatkan',
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _FacilityBadge(Icons.workspace_premium_outlined, 'E-Sertifikat 6 Jam'),
              _FacilityBadge(Icons.restaurant_outlined, 'Makan Siang & Snack'),
              _FacilityBadge(Icons.handyman_outlined, 'Sarung Tangan & Alat'),
              _FacilityBadge(Icons.diversity_3_outlined, 'Jejaring Relawan'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Peta Lokasi Kegiatan',
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 8),
          Container(
            height: 92,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F2EC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text('Pintu Masuk Utama TWA Angke Kapuk',
                  style: raFont(12, FontWeight.w600, const Color(0xFF356A3D))),
            ),
          ),
        ],
      ),
    );
  }
}

class _FacilityBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FacilityBadge(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: DesignTokens.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: const Color(0xFF356A3D)),
          const SizedBox(width: 6),
          Text(label, style: raFont(11.5, FontWeight.w600, DesignTokens.textPrimary)),
        ],
      ),
    );
  }
}
