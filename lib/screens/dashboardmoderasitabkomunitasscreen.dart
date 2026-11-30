/// <code-connect file="Figma" node-id="2601-6916" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/backend_service.dart';
import '../widgets/moderasi_shared.dart';
import '../widgets/ruang_aksi_components.dart';

class DashboardModerasiTabKomunitasScreen extends StatefulWidget {
  const DashboardModerasiTabKomunitasScreen({super.key});

  @override
  State<DashboardModerasiTabKomunitasScreen> createState() =>
      _DashboardModerasiTabKomunitasScreenState();
}

class _DashboardModerasiTabKomunitasScreenState
    extends State<DashboardModerasiTabKomunitasScreen> {
  List<Map<String, dynamic>> _items =
      List.from(DemoSession.moderationCommunities);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      BackendService.fetchModerationQueue('communities'),
      BackendService.fetchModerationQueue('campaigns'),
      BackendService.fetchModerationQueue('donations'),
    ]);
    if (mounted) setState(() => _items = results[0]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          color: const Color(0xFF356A3D),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const ModerasiHeader(activeTab: 0, title: 'Antrean Moderasi Komunitas'),
                const SizedBox(height: 14),
                if (_items.isEmpty)
                  SectionCard(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'Semua pengajuan komunitas sudah ditinjau ✓',
                          style: raFont(13, FontWeight.w600, DesignTokens.textSecondary),
                        ),
                      ),
                    ),
                  )
                else
                  ..._items.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _communityCard(context, item),
                      )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _communityCard(BuildContext context, Map<String, dynamic> item) {
    final id = (item['id'] ?? item['community_id'] ?? '').toString();
    final name = (item['nama_komunitas'] ?? item['name'] ?? '-').toString();
    final loc = (item['alamat_posko'] ?? item['loc'] ?? '-').toString();
    final pic = (item['pic'] ?? item['no_wa_komunitas'] ?? '-').toString();
    final desc = (item['deskripsi'] ?? item['desc'] ?? '').toString();
    final docs = (item['docs'] is List)
        ? (item['docs'] as List).map((e) => e.toString()).toList()
        : const ['KTP Ketua', 'Selfie KYC', 'Rekening'];

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFFECFDF3),
                child: Icon(Icons.groups, size: 18, color: Color(0xFF356A3D)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                    Text(loc, style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('Menunggu',
                    style: raFont(10, FontWeight.w700, const Color(0xFFB45309))),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Diajukan oleh: $pic',
              style: raFont(11, FontWeight.w600, DesignTokens.textPrimary)),
          if (desc.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(desc, style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: docs
                .map((d) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2FE),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(d,
                          style: raFont(10, FontWeight.w600, const Color(0xFF0369A1))),
                    ))
                .toList(),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: () async {
                DemoSession.activeModerationId = id;
                DemoSession.activeModerationItem = item;
                await Navigator.of(context).pushNamed(
                  '/tinjau-komunitas-verifikasi-kyc',
                  arguments: item,
                );
                _load();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('Tinjau Berkas & Kurasi →',
                  style: raFont(12.5, FontWeight.w700, Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
