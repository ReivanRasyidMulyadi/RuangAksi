/// <code-connect file="Figma" node-id="2601-3594" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../widgets/profil_shared.dart';
import '../widgets/ruang_aksi_components.dart';

class ProfilKomunitasTerverifikasiScreen extends StatefulWidget {
  const ProfilKomunitasTerverifikasiScreen({super.key});

  @override
  State<ProfilKomunitasTerverifikasiScreen> createState() =>
      _ProfilKomunitasTerverifikasiScreenState();
}

class _ProfilKomunitasTerverifikasiScreenState
    extends State<ProfilKomunitasTerverifikasiScreen> with RouteAware {
  Map<String, dynamic> _stats = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) appRouteObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _loadStats();
  }

  Future<void> _loadStats() async {
    final res = await BackendService.fetchCommunityStats();
    if (mounted) {
      setState(() {
        _stats = res;
        _loading = false;
      });
    }
  }

  String _formatRp(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  @override
  Widget build(BuildContext context) {
    final user = DemoSession.current;
    final community =
        (_stats['community'] as Map<String, dynamic>?) ?? DemoSession.myCommunity;
    final statusVerif = community?['status_verifikasi']?.toString() ?? 'none';

    return Scaffold(
      backgroundColor: DesignTokens.background,
      bottomNavigationBar: const RuangAksiBottomNav(currentIndex: 2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: DesignTokens.textPrimary, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text('Profil Komunitas',
            style: raFont(16, FontWeight.w700, DesignTokens.textPrimary)),
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        color: const Color(0xFF356A3D),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              ProfileUserCard(
                location: user.domicile,
                bio: user.bio,
                roleBadges: [
                  if (community != null)
                    _roleChip(
                      statusVerif == 'verified' ? 'Admin Komunitas' : 'Pengelola Komunitas',
                      const Color(0xFFECFDF3),
                      const Color(0xFF356A3D),
                    ),
                  if (user.interests.isNotEmpty)
                    _roleChip(
                      user.interests.first,
                      const Color(0xFFFFF4E5),
                      const Color(0xFFB45309),
                    ),
                ],
                onEdit: () async {
                  await Navigator.of(context).pushNamed('/edit-profil-lengkap');
                  if (mounted) setState(() {});
                },
              ),
              const SizedBox(height: 14),
              if (_loading && community == null)
                const SectionCard(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                )
              else if (community == null)
                _buildNoCommunityCard(context)
              else ...[
                _buildMyCommunityCard(context, community, statusVerif),
                const SizedBox(height: 14),
                _buildActivityNotifications(context),
              ],
              const SizedBox(height: 14),
              ProfilePreferencesSection(includeCommunitySettings: community != null),
            ],
          ),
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

  Widget _buildNoCommunityCard(BuildContext context) {
    return SectionCard(
      child: Column(
        children: [
          Text('Belum Ada Komunitas Terdaftar',
              style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 6),
          Text(
            'Daftarkan komunitasmu terlebih dahulu untuk mengelola penggalangan dana dan relawan.',
            textAlign: TextAlign.center,
            style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context)
                  .pushNamed('/daftarkan-komunitas-langkah1-profil'),
              icon: const Icon(Icons.add_circle_outline, size: 17),
              label: const Text('Daftarkan Komunitas'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyCommunityCard(
      BuildContext context, Map<String, dynamic> community, String statusVerif) {
    final name = (community['nama_komunitas'] ?? community['name'] ?? '-').toString();
    final category = (community['kategori'] ?? '-').toString();
    final loc = (community['alamat_posko'] ?? community['loc'] ?? '-').toString();
    final actions = (_stats['actions'] as List?) ?? [];
    final donations = (_stats['donations'] as List?) ?? [];
    final totalFunds = (_stats['totalFunds'] as int?) ?? 0;
    final acceptedVol = (_stats['acceptedVolunteers'] as int?) ?? 0;
    final isVerified = statusVerif == 'verified';

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Komunitas Saya',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              _roleChip(
                isVerified
                    ? 'Terverifikasi'
                    : (statusVerif == 'rejected' ? 'Perlu Revisi' : 'Menunggu Kurasi'),
                isVerified ? const Color(0xFFE0F2FE) : const Color(0xFFFFF4E5),
                isVerified ? const Color(0xFF0369A1) : const Color(0xFFB45309),
              ),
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
                    Text(name,
                        style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                    Text(
                      '$category • $loc\n$acceptedVol Relawan Diterima • ${actions.length} Aksi',
                      style: raFont(11, FontWeight.w400, DesignTokens.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _miniMetric('Total Dana Terkumpul', _formatRp(totalFunds)),
              const SizedBox(width: 8),
              _miniMetric('Total Kontribusi', '${donations.length} Donasi'),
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

  Widget _buildActivityNotifications(BuildContext context) {
    final pendingVol = (_stats['pendingVolunteers'] as int?) ?? 0;
    final pendingGoods = (_stats['pendingGoods'] as int?) ?? 0;
    final actions = (_stats['actions'] as List?) ?? [];
    final attentionCount =
        (pendingVol > 0 ? 1 : 0) + (pendingGoods > 0 ? 1 : 0) + (actions.isNotEmpty ? 1 : 0);

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Aktivitas Komunitas',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              if (attentionCount > 0)
                Text('$attentionCount Aktivitas',
                    style: raFont(11, FontWeight.w700, const Color(0xFFD97706))),
            ],
          ),
          const SizedBox(height: 10),
          if (attentionCount == 0)
            Text(
              'Belum ada aktivitas komunitas yang perlu ditinjau.',
              style: raFont(12, FontWeight.w400, DesignTokens.textSecondary),
            ),
          if (pendingVol > 0) ...[
            InkWell(
              onTap: () => Navigator.of(context)
                  .pushNamed('/kelola-kontribusi-tab-pendaftar-relawan'),
              borderRadius: BorderRadius.circular(10),
              child: Container(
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
                      child: Text('$pendingVol Pendaftaran Relawan menunggu seleksi',
                          style: raFont(11.5, FontWeight.w600, DesignTokens.textPrimary)),
                    ),
                    Text('Tinjau Sekarang →',
                        style: raFont(11, FontWeight.w700, const Color(0xFFB45309))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (pendingGoods > 0) ...[
            InkWell(
              onTap: () => Navigator.of(context)
                  .pushNamed('/kelola-kontribusi-tab-donasi-barang'),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.inventory_2_outlined, color: Color(0xFFB45309)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('$pendingGoods Donasi Barang menunggu konfirmasi',
                          style: raFont(11.5, FontWeight.w600, DesignTokens.textPrimary)),
                    ),
                    Text('Tinjau Sekarang →',
                        style: raFont(11, FontWeight.w700, const Color(0xFFB45309))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (actions.isNotEmpty)
            InkWell(
              onTap: () {
                DemoSession.activeCampaign =
                    Map<String, dynamic>.from(actions.first as Map);
                Navigator.of(context).pushNamed('/unggah-laporan-transparansi');
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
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
                      child: Text('Unggah Laporan Transparansi (LPJ)',
                          style: raFont(11.5, FontWeight.w600, DesignTokens.textPrimary)),
                    ),
                    Text('Unggah Dokumen →',
                        style: raFont(11, FontWeight.w700, DesignTokens.error)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
