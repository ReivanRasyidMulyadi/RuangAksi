/// <code-connect file="Figma" node-id="2601-6619" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/supabase_service.dart';
import '../widgets/moderasi_shared.dart';
import '../widgets/ruang_aksi_components.dart';

class DashboardModerasiTabAksiScreen extends StatefulWidget {
  const DashboardModerasiTabAksiScreen({super.key});

  @override
  State<DashboardModerasiTabAksiScreen> createState() =>
      _DashboardModerasiTabAksiScreenState();
}

class _DashboardModerasiTabAksiScreenState
    extends State<DashboardModerasiTabAksiScreen> {
  List<Map<String, dynamic>> _items = List.from(DemoSession.moderationActions);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await SupabaseService.fetchModerationQueue('campaigns');
    if (mounted) setState(() => _items = rows);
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
                const ModerasiHeader(activeTab: 1, title: 'Antrean Moderasi Aksi'),
                const SizedBox(height: 14),
                if (_items.isEmpty)
                  SectionCard(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'Semua pengajuan aksi sudah selesai ditinjau ✓',
                          style: raFont(13, FontWeight.w600, DesignTokens.textSecondary),
                        ),
                      ),
                    ),
                  )
                else
                  ..._items.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _actionCard(
                          context,
                          id: (item['id'] ?? '').toString(),
                          tag: (item['tag'] ??
                                  (item['type'] == 'donation'
                                      ? 'Kampanye Donasi'
                                      : 'Volunteer + Lapangan'))
                              .toString(),
                          title: (item['title'] ?? 'Pengajuan Aksi').toString(),
                          org: (item['organizer'] ?? 'Komunitas RuangAksi').toString(),
                          meta: (item['meta'] ??
                                  '${item['location'] ?? 'Indonesia'} • ${item['event_date'] ?? 'Segera'}')
                              .toString(),
                          note: (item['note'] ?? item['description'] ?? '').toString(),
                        ),
                      )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionCard(
    BuildContext context, {
    required String id,
    required String tag,
    required String title,
    required String org,
    required String meta,
    required String note,
  }) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF3),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(tag,
                    style: raFont(10, FontWeight.w700, const Color(0xFF356A3D))),
              ),
              Text('Menunggu Kurasi',
                  style: raFont(10.5, FontWeight.w700, const Color(0xFFB45309))),
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
          Text(org, style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary)),
          const SizedBox(height: 8),
          Text(meta, style: raFont(11, FontWeight.w500, DesignTokens.textPrimary)),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(note,
                style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: () async {
                DemoSession.activeModerationId = id;
                await Navigator.of(context).pushNamed('/tinjau-pengajuan-aksi');
                _load();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('Kurasi Proposal Aksi →',
                  style: raFont(12.5, FontWeight.w700, Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
