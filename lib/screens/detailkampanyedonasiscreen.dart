/// <code-connect file="Figma" node-id="2601-729" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../widgets/ruang_aksi_components.dart';

class DetailKampanyeDonasiScreen extends StatefulWidget {
  const DetailKampanyeDonasiScreen({super.key});

  @override
  State<DetailKampanyeDonasiScreen> createState() =>
      _DetailKampanyeDonasiScreenState();
}

class _DetailKampanyeDonasiScreenState
    extends State<DetailKampanyeDonasiScreen> {
  int _activeTab = 0; // 0: Deskripsi, 1: Kabar
  bool _bookmarked = false;
  bool _faqExpanded = false;
  List<Map<String, dynamic>> _donors = [];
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
      _loadExtras(actionId);
    }
  }

  Future<void> _loadExtras(String actionId) async {
    final results = await Future.wait([
      BackendService.fetchActionDonors(actionId),
      BackendService.fetchActionReports(actionId),
    ]);
    if (mounted) {
      setState(() {
        _donors = results[0];
        _reports = results[1];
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

  void _showDonateOptions() {
    DemoSession.activeCampaign = _campaign;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pilih Jenis Donasi',
                style: raFont(16, FontWeight.w700, DesignTokens.textPrimary)),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFECFDF3),
                child: Icon(Icons.payments_outlined, color: Color(0xFF356A3D)),
              ),
              title: Text('Donasi Dana',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              subtitle: Text('Transfer via rekening resmi komunitas',
                  style: raFont(12, FontWeight.w400, DesignTokens.textSecondary)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).pushNamed('/donasi-dana-nominal-pembayaran');
              },
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFFFF4E5),
                child: Icon(Icons.inventory_2_outlined, color: Color(0xFFD97706)),
              ),
              title: Text('Donasi Barang / Logistik',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              subtitle: Text('Drop-off, kurir mandiri, atau community pick-up',
                  style: raFont(12, FontWeight.w400, DesignTokens.textSecondary)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).pushNamed('/donasi-barang-layak-pakai');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAllDonorsSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Daftar Donatur (${_donors.length})',
                style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
            const SizedBox(height: 12),
            if (_donors.isEmpty)
              Text('Belum ada donatur tercatat pada kampanye ini.',
                  style: raFont(12.5, FontWeight.w400, DesignTokens.textSecondary))
            else
              ..._donors.take(8).map((d) {
                final name = (d['donor'] ?? 'Donatur').toString();
                final init = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'D';
                final isGoods = d['jenis'] == 'barang' || d['donation_type'] == 'goods';
                final amt = isGoods
                    ? (d['items_summary'] ?? d['detail_barang'] ?? 'Barang').toString()
                    : _formatRp(((d['nominal'] ?? d['amount'] ?? 0) as num).toInt());
                final time = (d['time'] ?? '').toString();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _donorRow(init, name, amt, time),
                );
              }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _campaign;
    final title = (c['title'] ?? c['judul'] ?? 'Detail Kampanye Donasi').toString();
    final organizer = (c['organizer'] ?? c['nama_komunitas'] ?? '-').toString();
    final location = (c['location'] ?? c['lokasi_kegiatan'] ?? '-').toString();
    final desc = (c['deskripsi'] ?? c['note'] ?? 'Belum ada deskripsi kampanye.').toString();
    final collected = ((c['collected_amount'] ?? c['dana_terkumpul']) as num?)?.toInt() ?? 0;
    final target = ((c['target_amount'] ?? c['target_dana']) as num?)?.toInt() ?? 0;
    final eventDate = (c['event_date'] ?? c['tanggal_kegiatan'] ?? '-').toString();

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Campaign Detail'),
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
                onTap: () {
                  setState(() => _bookmarked = !_bookmarked);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_bookmarked
                          ? 'Kampanye disimpan ke favorit'
                          : 'Kampanye dihapus dari favorit'),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: DesignTokens.inputBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _bookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: _bookmarked ? const Color(0xFF356A3D) : DesignTokens.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: _showDonateOptions,
                    icon: const Icon(Icons.volunteer_activism_rounded, size: 18),
                    label: Text('Donasi Sekarang',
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
            _buildHeroBanner(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCampaignHeader(title, organizer, location),
                  const SizedBox(height: 16),
                  _buildFundingProgressCard(collected, target, eventDate),
                  const SizedBox(height: 16),
                  _buildTabSwitcher(),
                  const SizedBox(height: 16),
                  if (_activeTab == 0) ...[
                    _buildBackgroundNarrative(desc),
                    const SizedBox(height: 16),
                    _buildPoskoLocationCard(location),
                    const SizedBox(height: 16),
                    _buildRecentDonorsCard(),
                    const SizedBox(height: 12),
                    _buildFaqCard(),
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

  Widget _buildHeroBanner() {
    return Container(
      height: 190,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF497659), Color(0xFF234730)],
        ),
      ),
      child: Stack(
        children: [
          const Center(
            child: Icon(Icons.groups_rounded, size: 64, color: Colors.white38),
          ),
          Positioned(
            left: 14,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.verified, size: 14, color: Color(0xFF356A3D)),
                  const SizedBox(width: 5),
                  Text('Program Terverifikasi Lembaga',
                      style: raFont(11, FontWeight.w600, DesignTokens.textPrimary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCampaignHeader(String title, String organizer, String location) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: raFont(18, FontWeight.w700, DesignTokens.textPrimary, height: 1.3),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const CircleAvatar(
              radius: 14,
              backgroundColor: Color(0xFFECFDF3),
              child: Icon(Icons.eco, size: 15, color: Color(0xFF356A3D)),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(organizer,
                        style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
                    const SizedBox(width: 4),
                    const Icon(Icons.verified, size: 14, color: Color(0xFF0284C7)),
                  ],
                ),
                Text(location,
                    style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFundingProgressCard(int collected, int target, String eventDate) {
    final progress = target > 0 ? (collected / target).clamp(0.0, 1.0) : 0.0;
    final pct = (progress * 100).round();

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dana Terkumpul',
                      style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                  Text(_formatRp(collected),
                      style: raFont(18, FontWeight.w700, const Color(0xFF356A3D))),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Target',
                      style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                  Text(target > 0 ? _formatRp(target) : '-',
                      style: raFont(13, FontWeight.w600, DesignTokens.textPrimary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFE5E7EB),
              color: const Color(0xFF356A3D),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _metricBox('$pct%', 'Tercapai'),
              const SizedBox(width: 8),
              _metricBox('${_donors.length}', 'Donatur'),
              const SizedBox(width: 8),
              _metricBox(eventDate, 'Jadwal'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricBox(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: DesignTokens.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: raFont(13, FontWeight.w700, DesignTokens.textPrimary),
            ),
            Text(label, style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Row(
      children: [
        _tabBtn(0, 'Deskripsi'),
        const SizedBox(width: 8),
        _tabBtn(1, 'Kabar (${_reports.length})'),
      ],
    );
  }

  Widget _tabBtn(int idx, String text) {
    final active = _activeTab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = idx),
        child: Container(
          height: 38,
          decoration: BoxDecoration(
            color: active ? Colors.white : const Color(0xFFEFF1F4),
            borderRadius: BorderRadius.circular(10),
            border: active ? Border.all(color: const Color(0xFF356A3D)) : null,
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: raFont(12.5, FontWeight.w700,
                active ? const Color(0xFF356A3D) : DesignTokens.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundNarrative(String desc) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Latar Belakang Kampanye',
              style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 8),
          Text(
            desc,
            style: raFont(12.5, FontWeight.w400, DesignTokens.textSecondary, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildPoskoLocationCard(String location) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Lokasi Penyaluran / Posko',
              style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 6),
          Text(
            location,
            style: raFont(12, FontWeight.w400, DesignTokens.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentDonorsCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Donatur Terbaru (${_donors.length})',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              GestureDetector(
                onTap: _showAllDonorsSheet,
                child: Text('Lihat Semua',
                    style: raFont(11.5, FontWeight.w600, const Color(0xFF356A3D))),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_donors.isEmpty)
            Text(
              'Belum ada donatur untuk kampanye ini. Jadilah yang pertama berkontribusi!',
              style: raFont(12, FontWeight.w400, DesignTokens.textSecondary),
            )
          else
            ..._donors.take(3).map((d) {
              final name = (d['donor'] ?? 'Donatur').toString();
              final init = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'D';
              final isGoods = d['jenis'] == 'barang' || d['donation_type'] == 'goods';
              final amt = isGoods
                  ? (d['items_summary'] ?? d['detail_barang'] ?? 'Barang').toString()
                  : _formatRp(((d['nominal'] ?? d['amount'] ?? 0) as num).toInt());
              final time = (d['time'] ?? '').toString();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _donorRow(init, name, amt, time),
              );
            }),
        ],
      ),
    );
  }

  Widget _donorRow(String init, String name, String amount, String msg) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: const Color(0xFFECFDF3),
          child: Text(init, style: raFont(11, FontWeight.w700, const Color(0xFF356A3D))),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: raFont(12.5, FontWeight.w600, DesignTokens.textPrimary)),
              if (msg.isNotEmpty)
                Text(msg, style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
            ],
          ),
        ),
        Text(amount, style: raFont(12.5, FontWeight.w700, const Color(0xFF356A3D))),
      ],
    );
  }

  Widget _buildReportsTab() {
    if (_reports.isEmpty) {
      return SectionCard(
        child: Text(
          'Belum ada kabar atau laporan penyaluran yang diterbitkan untuk kampanye ini.',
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
                      Text((r['judul_laporan'] ?? 'Laporan Penyaluran').toString(),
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

  Widget _buildFaqCard() {
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _faqExpanded = !_faqExpanded),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Bagaimana cara mengirim donasi barang langsung?',
                    style: raFont(12.5, FontWeight.w600, DesignTokens.textPrimary),
                  ),
                ),
                Icon(
                  _faqExpanded ? Icons.expand_less : Icons.expand_more,
                  color: DesignTokens.textSecondary,
                ),
              ],
            ),
          ),
          if (_faqExpanded) ...[
            const SizedBox(height: 8),
            Text(
              'Klik "Donasi Sekarang" lalu pilih Donasi Barang untuk mengisi formulir drop-off, kurir mandiri, atau penjemputan komunitas.',
              style: raFont(12, FontWeight.w400, DesignTokens.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
