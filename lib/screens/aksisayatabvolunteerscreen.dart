/// <code-connect file="Figma" node-id="2601-2967" />
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../widgets/ruang_aksi_components.dart';

class AksiSayaTabVolunteerScreen extends StatefulWidget {
  const AksiSayaTabVolunteerScreen({super.key});

  @override
  State<AksiSayaTabVolunteerScreen> createState() =>
      _AksiSayaTabVolunteerScreenState();
}

class _AksiSayaTabVolunteerScreenState
    extends State<AksiSayaTabVolunteerScreen> with RouteAware {
  int _filterIdx = 0;
  final _filters = const ['Semua', 'Diterima', 'Menunggu', 'Ditolak'];
  List<Map<String, dynamic>> _regs = [];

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
      BackendService.fetchVolunteerRegistrations(),
      BackendService.fetchDonations(),
    ]);
    if (mounted) setState(() => _regs = results[0]);
  }

  Future<void> _openWhatsAppGroup(String actionId) async {
    final privateLink = await BackendService.fetchPrivateGroupLink(actionId);
    if (privateLink == null || privateLink.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tautan grup WhatsApp belum diatur oleh penyelenggara.'),
          ),
        );
      }
      return;
    }
    final uri = Uri.parse(privateLink.trim());
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _regs.where((r) {
      final st = (r['status_pendaftaran'] ?? r['status'] ?? 'menunggu_konfirmasi').toString();
      if (_filterIdx == 1) return st == 'diterima' || st == 'accepted';
      if (_filterIdx == 2) return st == 'menunggu_konfirmasi' || st == 'pending';
      if (_filterIdx == 3) return st == 'ditolak' || st == 'rejected';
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
                if (filtered.isEmpty)
                  SectionCard(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Center(
                        child: Text(
                          'Belum ada pendaftaran relawan.',
                          style: raFont(13, FontWeight.w600, DesignTokens.textSecondary),
                        ),
                      ),
                    ),
                  )
                else
                  ...filtered.map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildAcceptedCard(r),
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
            child: GestureDetector(
              onTap: () => pushTabReplacement(context, '/aksi-saya-tab-donasi'),
              child: SizedBox(
                height: 40,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.favorite_border,
                        size: 15, color: DesignTokens.textSecondary),
                    const SizedBox(width: 6),
                    Text('Donasi (${DemoSession.localDonations.length})',
                        style: raFont(12.5, FontWeight.w600, DesignTokens.textSecondary)),
                  ],
                ),
              ),
            ),
          ),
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
                  const Icon(Icons.groups_rounded, size: 16, color: Colors.white),
                  const SizedBox(width: 6),
                  Text('Volunteer (${_regs.length})',
                      style: raFont(12.5, FontWeight.w700, Colors.white)),
                ],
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

  Widget _buildAcceptedCard(Map<String, dynamic> r) {
    final status =
        (r['status_pendaftaran'] ?? r['status'] ?? 'menunggu_konfirmasi').toString();
    final isAccepted = status == 'diterima' || status == 'accepted';
    final isRejected = status == 'ditolak' || status == 'rejected';
    final actionId = (r['action_id'] ?? '').toString();

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _chip('Kegiatan Relawan', const Color(0xFFFFF4E5), const Color(0xFFB45309)),
              _chip(
                isAccepted
                    ? 'Diterima'
                    : (isRejected ? 'Ditolak' : 'Menunggu Konfirmasi'),
                isAccepted
                    ? const Color(0xFFECFDF3)
                    : (isRejected
                        ? const Color(0xFFFEF2F2)
                        : const Color(0xFFE0F2FE)),
                isAccepted
                    ? const Color(0xFF356A3D)
                    : (isRejected ? DesignTokens.error : const Color(0xFF0369A1)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text((r['title'] ?? 'Kegiatan Volunteer').toString(),
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          Text((r['organizer'] ?? '-').toString(),
              style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Penugasan:',
                        style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                    _chip((r['divisi_pilihan'] ?? r['division'] ?? '-').toString(),
                        const Color(0xFFECFDF3), const Color(0xFF356A3D)),
                  ],
                ),
                const SizedBox(height: 4),
                Text((r['schedule'] ?? '-').toString(),
                    style: raFont(11, FontWeight.w500, DesignTokens.textPrimary)),
                Text((r['location'] ?? '-').toString(),
                    style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (isAccepted)
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton.icon(
                onPressed: () => _openWhatsAppGroup(actionId),
                icon: const Icon(Icons.chat_rounded, size: 16),
                label: Text('Gabung Grup WhatsApp Relawan',
                    style: raFont(12.5, FontWeight.w700, Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF356A3D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            )
          else if (!isRejected)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Tautan grup WhatsApp akan ditampilkan otomatis setelah pendaftaran Anda diterima.',
                style: raFont(11, FontWeight.w500, DesignTokens.textSecondary),
              ),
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
