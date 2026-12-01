/// <code-connect file="Figma" node-id="2601-2751" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../widgets/ruang_aksi_components.dart';

class AksiSayaTabDonasiScreen extends StatefulWidget {
  const AksiSayaTabDonasiScreen({super.key});

  @override
  State<AksiSayaTabDonasiScreen> createState() =>
      _AksiSayaTabDonasiScreenState();
}

class _AksiSayaTabDonasiScreenState extends State<AksiSayaTabDonasiScreen>
    with RouteAware {
  int _filterIdx = 0;
  final _filters = const ['Semua', 'Donasi Dana', 'Donasi Barang', 'Menunggu'];
  List<Map<String, dynamic>> _donations = [];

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
    final results = await Future.wait([
      BackendService.fetchDonations(),
      BackendService.fetchVolunteerRegistrations(),
    ]);
    if (mounted) setState(() => _donations = results[0]);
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

  void _showReceiptDialog(Map<String, dynamic> d) {
    final ref = (d['donation_id'] ?? d['ref'] ?? d['id'] ?? '-').toString();
    final title = (d['judul_kampanye'] ?? d['title'] ?? 'Donasi').toString();
    final isGoods = d['jenis'] == 'barang' || d['donation_type'] == 'goods';
    final amount = ((d['nominal'] ?? d['amount'] ?? 0) as num).toInt();
    final status = (d['status_transaksi'] ?? d['status'] ?? 'menunggu_konfirmasi').toString();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('E-Kwitansi Donasi Resmi',
            style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('No. Ref: $ref',
                style: raFont(12, FontWeight.w700, const Color(0xFF356A3D))),
            const SizedBox(height: 6),
            Text(title,
                style: raFont(13, FontWeight.w600, DesignTokens.textPrimary)),
            const SizedBox(height: 6),
            Text(
              isGoods
                  ? 'Barang: ${d['detail_barang'] ?? d['items_summary'] ?? '-'}'
                  : 'Nominal: ${_formatRp(amount)}',
              style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary),
            ),
            Text('Status: $status',
                style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _donations.where((d) {
      final isGoods = d['jenis'] == 'barang' || d['donation_type'] == 'goods';
      final st = (d['status_transaksi'] ?? d['status'] ?? '').toString();
      if (_filterIdx == 1) return !isGoods;
      if (_filterIdx == 2) return isGoods;
      if (_filterIdx == 3) return st == 'pending' || st == 'menunggu_konfirmasi';
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: DesignTokens.background,
      bottomNavigationBar: const RuangAksiBottomNav(currentIndex: 1),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildTopHeader(),
                const SizedBox(height: 14),
                _buildTabSwitcher(context),
                const SizedBox(height: 12),
                _buildFilters(),
                const SizedBox(height: 14),
                if (items.isEmpty)
                  SectionCard(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Center(
                        child: Text(
                          'Belum ada riwayat donasi.',
                          style: raFont(13, FontWeight.w600, DesignTokens.textSecondary),
                        ),
                      ),
                    ),
                  )
                else
                  ...items.map((d) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildVerifiedDanaCard(d),
                      )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset('assets/images/logo_ruangaksi.png', width: 28, height: 28),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('RuangAksi', style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
            Text('Aksi Nyata Bersama',
                style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
          ],
        ),
        const Spacer(),
        const AksiSayaHeaderActions(),
      ],
    );
  }

  Widget _buildTabSwitcher(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF1F4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF356A3D),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite_border, size: 15, color: Colors.white),
                  const SizedBox(width: 6),
                  Text('Donasi (${_donations.length})',
                      style: raFont(12.5, FontWeight.w700, Colors.white)),
                ],
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => pushTabReplacement(context, '/aksi-saya-tab-volunteer'),
              child: SizedBox(
                height: 40,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.groups_outlined,
                        size: 16, color: DesignTokens.textSecondary),
                    const SizedBox(width: 6),
                    Text('Volunteer (${DemoSession.localRegistrations.length})',
                        style: raFont(12.5, FontWeight.w600, DesignTokens.textSecondary)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_filters.length, (i) {
          final active = _filterIdx == i;
          return GestureDetector(
            onTap: () => setState(() => _filterIdx = i),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: active ? const Color(0xFF356A3D) : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: active ? const Color(0xFF356A3D) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Text(
                _filters[i],
                style: raFont(11, FontWeight.w600,
                    active ? Colors.white : DesignTokens.textSecondary),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildVerifiedDanaCard(Map<String, dynamic> d) {
    final isGoods = d['jenis'] == 'barang' || d['donation_type'] == 'goods';
    final status = (d['status_transaksi'] ?? d['status'] ?? 'menunggu_konfirmasi').toString();
    final isVerified = status == 'verified' || status == 'diterima';
    final isRejected = status == 'rejected' || status == 'ditolak';
    final amount = ((d['nominal'] ?? d['amount'] ?? 0) as num).toInt();

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _chip(
                isGoods ? 'Donasi Barang' : 'Donasi Dana',
                const Color(0xFFFFF4E5),
                const Color(0xFFB45309),
              ),
              _chip(
                isVerified
                    ? 'Terverifikasi'
                    : (isRejected ? 'Ditolak' : 'Menunggu Konfirmasi'),
                isVerified
                    ? const Color(0xFFECFDF3)
                    : (isRejected ? const Color(0xFFFEF2F2) : const Color(0xFFE0F2FE)),
                isVerified
                    ? const Color(0xFF356A3D)
                    : (isRejected ? DesignTokens.error : const Color(0xFF0369A1)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text((d['judul_kampanye'] ?? d['title'] ?? 'Donasi Kampanye').toString(),
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          Text((d['organizer'] ?? '-').toString(),
              style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isGoods ? 'Barang' : 'Nominal Donasi',
                          style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
                      Text(
                        isGoods
                            ? (d['detail_barang'] ?? d['items_summary'] ?? '-').toString()
                            : _formatRp(amount),
                        style: raFont(13.5, FontWeight.w700, const Color(0xFF356A3D)),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Waktu Transaksi',
                        style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
                    Text((d['time'] ?? 'Baru saja').toString(),
                        style: raFont(11, FontWeight.w600, DesignTokens.textPrimary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('No. Ref: ${d['donation_id'] ?? d['ref'] ?? d['id'] ?? '-'}',
                  style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
              OutlinedButton(
                onPressed: () => _showReceiptDialog(d),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0369A1),
                  side: const BorderSide(color: Color(0xFFBAE6FD)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                child: Text('Lihat Bukti & E-Kwitansi →',
                    style: raFont(11, FontWeight.w600, const Color(0xFF0369A1))),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: raFont(10.5, FontWeight.w700, fg)),
    );
  }
}
