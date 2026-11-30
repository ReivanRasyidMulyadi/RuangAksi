/// <code-connect file="Figma" node-id="2601-7972" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/backend_service.dart';
import '../widgets/ruang_aksi_components.dart';

class TinjauPengajuanAksiModalKonfirmasiPersetujuanScreen
    extends StatelessWidget {
  const TinjauPengajuanAksiModalKonfirmasiPersetujuanScreen({super.key});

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
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> item = args is Map<String, dynamic>
        ? args
        : (DemoSession.activeModerationItem ?? {});

    final id = (item['id'] ?? item['action_id'] ?? DemoSession.activeModerationId ?? '').toString();
    final title = (item['title'] ?? item['judul'] ?? '-').toString();
    final org = (item['organizer'] ?? item['nama_komunitas'] ?? '-').toString();
    final targetFunds = ((item['target_amount'] ?? item['target_dana'] ?? 0) as num).toInt();
    final targetVol = ((item['target_volunteers'] ?? item['kuota_maksimal'] ?? 0) as num).toInt();

    return Scaffold(
      backgroundColor: const Color(0xFF4B5563),
      appBar: const RuangAksiAppBar(title: 'Tinjau Proposal Aksi'),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SectionCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: Color(0xFFECFDF3),
                  child: Icon(Icons.check_circle, color: Color(0xFF356A3D), size: 28),
                ),
                const SizedBox(height: 12),
                Text('Setujui Pengajuan Aksi?',
                    style: raFont(16, FontWeight.w700, DesignTokens.textPrimary)),
                const SizedBox(height: 6),
                Text(
                  'Aksi "$title" oleh $org akan langsung dipublikasikan ke halaman Beranda.',
                  textAlign: TextAlign.center,
                  style: raFont(12, FontWeight.w400, DesignTokens.textSecondary),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: DesignTokens.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _row('ID Aksi', id.isEmpty ? '-' : id),
                      _row('Target Donasi', targetFunds > 0 ? _formatRp(targetFunds) : '-'),
                      _row('Target Relawan', targetVol > 0 ? '$targetVol Relawan' : '-'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (id.isNotEmpty) {
                        await BackendService.updateStatus('actions', id, 'approved');
                      }
                      if (context.mounted) {
                        Navigator.of(context)
                            .pushReplacementNamed('/dashboard-moderasi-tab-aksi');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF356A3D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text('✓ Ya, Setujui & Publikasikan',
                        style: raFont(13, FontWeight.w700, Colors.white)),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Batal'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
          Text(v, style: raFont(11.5, FontWeight.w700, DesignTokens.textPrimary)),
        ],
      ),
    );
  }
}
