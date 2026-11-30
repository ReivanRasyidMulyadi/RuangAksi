/// <code-connect file="Figma" node-id="2601-981" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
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
  List<Map<String, dynamic>> _reports = [];
  String _loadedActionId = '';

  Map<String, dynamic> get _campaign {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) return args;
    return DemoSession.activeCampaign ?? {};
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final actionId = (_campaign['action_id'] ?? _campaign['id'] ?? '').toString();
    if (actionId.isNotEmpty && actionId != _loadedActionId) {
      _loadedActionId = actionId;
      _loadReports(actionId);
    }
  }

  Future<void> _loadReports(String actionId) async {
    final rows = await BackendService.fetchActionReports(actionId);
    if (mounted) setState(() => _reports = rows);
  }

  void _showReportProblemDialog() {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Laporkan Kegiatan',
            style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Tuliskan kendala atau dugaan pelanggaran...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Laporan dikirim ke tim moderasi RuangAksi.')),
              );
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

  @override
  Widget build(BuildContext context) {
    final c = _campaign;
    final title = (c['title'] ?? c['judul'] ?? 'Detail Kegiatan Volunteer').toString();
    final organizer = (c['organizer'] ?? c['nama_komunitas'] ?? '-').toString();
    final eventDate = (c['event_date'] ?? c['tanggal_kegiatan'] ?? 'Segera').toString();
    final location = (c['location'] ?? c['lokasi_kegiatan'] ?? '-').toString();
    final desc = (c['deskripsi'] ?? c['note'] ?? 'Belum ada deskripsi kegiatan.').toString();
    final tags = ((c['sdg_tags'] ?? c['kategori_sdg']) as List?)
            ?.map((e) => e.toString())
            .toList() ??
        ['SDG 12', 'SDG 17'];
    final targetVol = ((c['target_volunteers'] ?? c['kuota_maksimal']) as num?)?.toInt() ?? 0;
    final regVol = ((c['registered_volunteers'] ?? c['jumlah_terdaftar']) as num?)?.toInt() ?? 0;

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
              InkWell(
                onTap: _showReportProblemDialog,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.flag_outlined, color: Color(0xFFD97706)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      DemoSession.activeCampaign = c;
                      Navigator.of(context).pushNamed('/daftar-relawan');
                    },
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
                  _buildSdgTags(tags),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: raFont(18, FontWeight.w700, DesignTokens.textPrimary, height: 1.3),
                  ),
                  const SizedBox(height: 12),
                  _buildOrganizerCard(organizer, location),
                  const SizedBox(height: 12),
                  _buildScheduleLocationCard(eventDate, location),
                  const SizedBox(height: 12),
                  _buildQuotaCard(regVol, targetVol),
                  const SizedBox(height: 14),
                  _buildDivisionsCard(),
                  const SizedBox(height: 14),
                  _buildTabs(),
                  const SizedBox(height: 14),
                  if (_activeTab == 0) ...[
                    _buildNarrativeCard(desc),
                    const SizedBox(height: 12),
                    _buildCriteriaCard(),
                    const SizedBox(height: 12),
                    _buildFacilitiesCard(),
                  ] else
                    _buildReportsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOrganizerProfile(BuildContext context, String organizer, String location) {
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
                          Flexible(
                            child: Text(organizer,
                                style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.verified, size: 16, color: Color(0xFF0284C7)),
                        ],
                      ),
                      Text('Terverifikasi • $location',
                          style: raFont(12, FontWeight.w500, DesignTokens.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Penyelenggara kegiatan kerelawanan resmi yang terdaftar dan telah terverifikasi di platform RuangAksi.',
              style: raFont(12.5, FontWeight.w400, DesignTokens.textPrimary),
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

  Widget _buildSdgTags(List<String> tags) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: tags
          .map((t) => _tag(t, const Color(0xFFECFDF3), const Color(0xFF356A3D)))
          .toList(),
    );
  }

  Widget _tag(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: raFont(10.5, FontWeight.w700, fg)),
    );
  }

  Widget _buildOrganizerCard(String organizer, String location) {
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
                    Flexible(
                      child: Text(organizer,
                          style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.verified, size: 14, color: Color(0xFF0284C7)),
                  ],
                ),
                Text(location,
                    style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => _showOrganizerProfile(context, organizer, location),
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

  Widget _buildScheduleLocationCard(String eventDate, String location) {
    return SectionCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 18, color: Color(0xFF356A3D)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tanggal & Waktu',
                        style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
                    Text(eventDate,
                        style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                  ],
                ),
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
                    Text(location,
                        style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuotaCard(int regVol, int targetVol) {
    final remaining = (targetVol - regVol).clamp(0, targetVol);
    final ratio = targetVol > 0 ? (regVol / targetVol).clamp(0.0, 1.0) : 0.0;

    return SectionCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sisa Kuota: $remaining Relawan',
                  style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
              Text(remaining > 0 ? 'Dibuka' : 'Penuh',
                  style: raFont(11, FontWeight.w700, const Color(0xFF356A3D))),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: const Color(0xFFE5E7EB),
              color: const Color(0xFF356A3D),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$regVol Relawan Terdaftar',
                  style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
              Text('Target: $targetVol Relawan',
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
              Text('Pilih saat mendaftar',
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
              _divTile('Dokumentasi', 'Foto & video kegiatan'),
              _divTile('Logistik', 'Perlengkapan lapangan'),
              _divTile('Konsumsi & P3K', 'Distribusi logistik & medis'),
              _divTile('Lapangan', 'Pelaksanaan aksi inti'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divTile(String name, String desc) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: DesignTokens.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(name, style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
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
        _tab(1, 'Kabar & Update (${_reports.length})'),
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

  Widget _buildNarrativeCard(String desc) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Latar Belakang & Dampak Aksi',
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 6),
          Text(
            desc,
            style: raFont(12, FontWeight.w400, DesignTokens.textSecondary, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildCriteriaCard() {
    final items = [
      'Sehat jasmani dan bersedia mengikuti arahan koordinator.',
      'Hadir tepat waktu di lokasi titik kumpul sesuai jadwal.',
      'Menjaga etika, keamanan, dan kebersihan selama kegiatan.',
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
              _FacilityBadge(Icons.workspace_premium_outlined, 'Sertifikat Partisipasi'),
              _FacilityBadge(Icons.handyman_outlined, 'Peralatan Lapangan'),
              _FacilityBadge(Icons.diversity_3_outlined, 'Jejaring Relawan'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReportsTab() {
    if (_reports.isEmpty) {
      return SectionCard(
        child: Text(
          'Belum ada kabar terbaru dari penyelenggara kegiatan ini.',
          style: raFont(12.5, FontWeight.w400, DesignTokens.textSecondary),
        ),
      );
    }
    return Column(
      children: _reports
          .map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text((r['judul_laporan'] ?? 'Kabar Terbaru').toString(),
                          style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                      const SizedBox(height: 4),
                      Text((r['tanggal_laporan'] ?? '').toString(),
                          style: raFont(11, FontWeight.w500, const Color(0xFF356A3D))),
                      const SizedBox(height: 6),
                      Text((r['deskripsi_hasil'] ?? '').toString(),
                          style: raFont(12, FontWeight.w400, DesignTokens.textSecondary)),
                    ],
                  ),
                ),
              ))
          .toList(),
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
