/// <code-connect file="Figma" node-id="2601-4859" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../widgets/ruang_aksi_components.dart';

class KelolaKomunitasSayaTampilanRapiScreen extends StatefulWidget {
  const KelolaKomunitasSayaTampilanRapiScreen({super.key});

  @override
  State<KelolaKomunitasSayaTampilanRapiScreen> createState() =>
      _KelolaKomunitasSayaTampilanRapiScreenState();
}

class _KelolaKomunitasSayaTampilanRapiScreenState
    extends State<KelolaKomunitasSayaTampilanRapiScreen> with RouteAware {
  int _filterIdx = 0;
  final _filters = const ['Semua', 'Aktif', 'Menunggu', 'Perlu Revisi'];
  Map<String, dynamic> _stats = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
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
    _load();
  }

  Future<void> _load() async {
    final res = await BackendService.fetchCommunityStats();
    if (mounted) {
      setState(() {
        _stats = res;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final community =
        (_stats['community'] as Map<String, dynamic>?) ?? DemoSession.myCommunity;
    final actions = (_stats['actions'] as List?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList() ??
        [];
    final pendingGoods = (_stats['pendingGoods'] as int?) ?? 0;
    final pendingVol = (_stats['pendingVolunteers'] as int?) ?? 0;
    final acceptedVol = (_stats['acceptedVolunteers'] as int?) ?? 0;

    final filteredActions = actions.where((a) {
      final st = (a['status'] ?? 'pending').toString();
      if (_filterIdx == 1) return st == 'approved' || st == 'active';
      if (_filterIdx == 2) return st == 'pending';
      if (_filterIdx == 3) return st == 'rejected';
      return true;
    }).toList();

    final activeCount = actions
        .where((a) => a['status'] == 'approved' || a['status'] == 'active')
        .length;
    final pendingCount = actions.where((a) => a['status'] == 'pending').length;

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Kelola Komunitas'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context)
              .pushNamed('/buat-pengajuan-aksi-kegiatan-volunteer');
          _load();
        },
        backgroundColor: const Color(0xFF356A3D),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('Buat Aksi', style: raFont(13, FontWeight.w700, Colors.white)),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: const Color(0xFF356A3D),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCommunityBanner(context, community, acceptedVol, actions.length),
              const SizedBox(height: 12),
              _buildStatsRow(activeCount, pendingCount, pendingVol),
              const SizedBox(height: 16),
              Text('Operasional Komunitas',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              const SizedBox(height: 8),
              _opTile(
                Icons.inventory_2_outlined,
                'Konfirmasi Donasi Barang',
                '$pendingGoods Menunggu',
                pendingGoods > 0
                    ? '$pendingGoods paket donasi barang menunggu konfirmasi'
                    : 'Belum ada paket barang menunggu verifikasi',
                const Color(0xFFB45309),
                () async {
                  await Navigator.of(context)
                      .pushNamed('/kelola-kontribusi-tab-donasi-barang');
                  _load();
                },
              ),
              const SizedBox(height: 8),
              _opTile(
                Icons.group_add_outlined,
                'Seleksi Calon Relawan',
                '$pendingVol Baru',
                pendingVol > 0
                    ? '$pendingVol pendaftar relawan menunggu peninjauan'
                    : 'Semua pendaftar relawan telah ditinjau',
                const Color(0xFF356A3D),
                () async {
                  await Navigator.of(context)
                      .pushNamed('/kelola-kontribusi-tab-pendaftar-relawan');
                  _load();
                },
              ),
              const SizedBox(height: 8),
              _opTile(
                Icons.assignment_outlined,
                'Unggah Laporan (LPJ)',
                'Transparansi',
                'Terbitkan laporan penyaluran dana dan dokumentasi aksi',
                DesignTokens.error,
                () {
                  if (actions.isNotEmpty) {
                    DemoSession.activeCampaign = actions.first;
                  }
                  Navigator.of(context).pushNamed('/unggah-laporan-transparansi');
                },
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
              if (_loading && actions.isEmpty)
                const SectionCard(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                )
              else if (filteredActions.isEmpty)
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
                )
              else
                ...filteredActions.map((a) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildActionCard(context, a),
                    )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommunityBanner(BuildContext context, Map<String, dynamic>? community,
      int acceptedVol, int totalActions) {
    final name = (community?['nama_komunitas'] ?? community?['name'] ?? 'Komunitas Saya').toString();
    final cat = (community?['kategori'] ?? 'Komunitas Sosial').toString();
    final st = (community?['status_verifikasi'] ?? 'pending').toString();
    final stLabel = st == 'verified'
        ? 'Terverifikasi'
        : (st == 'rejected' ? 'Perlu Revisi' : 'Menunggu Kurasi');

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
                    Text(name,
                        style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
                    Text('$stLabel • $cat',
                        style: raFont(11, FontWeight.w600, const Color(0xFF356A3D))),
                    Text('$acceptedVol Relawan • $totalActions Aksi Terdaftar',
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
              Text('Panel Pengelola Komunitas',
                  style: raFont(11, FontWeight.w600, DesignTokens.textSecondary)),
              InkWell(
                onTap: () => Navigator.of(context)
                    .pushNamed('/profil-komunitas-terverifikasi'),
                child: Text('Lihat Profil Komunitas ↗',
                    style: raFont(11.5, FontWeight.w700, const Color(0xFF356A3D))),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(int activeCount, int pendingCount, int pendingVol) {
    return Row(
      children: [
        _statBox('Aksi Aktif', '$activeCount', 'Terpublikasi'),
        const SizedBox(width: 8),
        _statBox('Menunggu', '$pendingCount', 'Kurasi Moderator'),
        const SizedBox(width: 8),
        _statBox('Pendaftar', '$pendingVol', 'Perlu Seleksi'),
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

  Widget _buildActionCard(BuildContext context, Map<String, dynamic> a) {
    final actionId = (a['action_id'] ?? a['id'] ?? '').toString();
    final isVolunteer = a['type'] == 'volunteer' || a['tipe_aksi'] == 'volunteer';
    final status = (a['status'] ?? 'pending').toString();
    final title = (a['title'] ?? a['judul'] ?? '-').toString();
    final regVol = ((a['registered_volunteers'] ?? a['jumlah_terdaftar']) as num?)?.toInt() ?? 0;
    final targetVol = ((a['target_volunteers'] ?? a['kuota_maksimal']) as num?)?.toInt() ?? 0;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(isVolunteer ? 'Kegiatan Volunteer' : 'Kampanye Donasi',
                  style: raFont(11, FontWeight.w600, DesignTokens.textSecondary)),
              Text(
                status == 'approved'
                    ? '• Aktif'
                    : (status == 'rejected' ? '• Perlu Revisi' : '• Menunggu'),
                style: raFont(
                  11,
                  FontWeight.w700,
                  status == 'approved'
                      ? const Color(0xFF356A3D)
                      : (status == 'rejected' ? DesignTokens.error : const Color(0xFFB45309)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(title, style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 8),
          if (isVolunteer)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Pendaftar Terkonfirmasi',
                    style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                Text('$regVol / $targetVol Kuota',
                    style: raFont(12, FontWeight.w700, const Color(0xFF356A3D))),
              ],
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    DemoSession.activeCampaign = a;
                    Navigator.of(context).pushNamed(
                      isVolunteer
                          ? '/kelola-kontribusi-tab-pendaftar-relawan'
                          : '/kelola-kontribusi-tab-donasi-barang',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF356A3D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  child: Text(
                    isVolunteer ? 'Kelola Relawan ($regVol)' : 'Kelola Donasi',
                    style: raFont(11.5, FontWeight.w600, Colors.white),
                  ),
                ),
              ),
              if (isVolunteer) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showBroadcastDialog(actionId, title),
                    child: Text('Kirim Broadcast',
                        style: raFont(11.5, FontWeight.w600, DesignTokens.textPrimary)),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showBroadcastDialog(String actionId, String title) {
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
            Text('Pesan untuk relawan kegiatan "$title".',
                style: raFont(12, FontWeight.w400, DesignTokens.textSecondary)),
            const SizedBox(height: 10),
            TextField(
              controller: msgCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Tulis pengumuman atau arahan persiapan kegiatan...',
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
            onPressed: () async {
              final text = msgCtrl.text.trim();
              if (text.isEmpty) return;
              Navigator.of(ctx).pop();
              await BackendService.sendVolunteerBroadcast(actionId, text);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Broadcast berhasil dikirim!'),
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
