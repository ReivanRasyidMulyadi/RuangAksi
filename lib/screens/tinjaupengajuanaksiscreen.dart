/// <code-connect file="Figma" node-id="2601-7539" />
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../widgets/ruang_aksi_components.dart';

class TinjauPengajuanAksiScreen extends StatelessWidget {
  const TinjauPengajuanAksiScreen({super.key});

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

    final id = (item['id'] ?? item['action_id'] ?? DemoSession.activeModerationId ?? '-').toString();
    final org = (item['organizer'] ?? item['nama_komunitas'] ?? '-').toString();
    final loc = (item['location'] ?? item['lokasi_kegiatan'] ?? '-').toString();
    final picName = (item['pic_name'] ?? org).toString();
    final picPhone = (item['pic_phone'] ?? '').toString();
    final bankInfo = (item['bank_info'] ?? '-').toString();
    final title = (item['title'] ?? item['judul'] ?? '-').toString();
    final desc = (item['deskripsi'] ?? item['note'] ?? '-').toString();
    final targetFunds = ((item['target_amount'] ?? item['target_dana'] ?? 0) as num).toInt();
    final targetVol = ((item['target_volunteers'] ?? item['kuota_maksimal'] ?? 0) as num).toInt();

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Tinjau Proposal Aksi'),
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
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    if (id != '-') {
                      await BackendService.updateStatus('actions', id, 'rejected');
                    }
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: DesignTokens.error,
                    side: const BorderSide(color: Color(0xFFFECACA)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('✕ Tolak / Revisi'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pushNamed(
                    '/tinjau-pengajuan-aksi-modal-konfirmasi-persetujuan',
                    arguments: item,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF356A3D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('✓ Setujui Aksi'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('ID Aksi: $id',
                    style: raFont(11, FontWeight.w600, DesignTokens.textSecondary)),
                Text('Menunggu Kurasi',
                    style: raFont(11, FontWeight.w700, const Color(0xFFB45309))),
              ],
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(org, style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
                  Text(loc, style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Ketua PIC: $picName',
                          style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
                      if (picPhone.isNotEmpty && picPhone != '-')
                        InkWell(
                          onTap: () async {
                            final digits = picPhone.replaceAll(RegExp(r'\D'), '');
                            final uri = Uri.parse('https://wa.me/$digits');
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          },
                          child: Text('Chat PIC ↗',
                              style: raFont(11.5, FontWeight.w700, const Color(0xFF356A3D))),
                        ),
                    ],
                  ),
                  if (bankInfo.trim().isNotEmpty && bankInfo != '-') ...[
                    const SizedBox(height: 6),
                    Text(bankInfo,
                        style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _targetBox('Target Donasi', targetFunds > 0 ? _formatRp(targetFunds) : '-'),
                      const SizedBox(width: 8),
                      _targetBox('Target Relawan', targetVol > 0 ? '$targetVol Relawan' : '-'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Ringkasan Proposal',
                      style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 4),
                  Text(desc, style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _targetBox(String label, String val) {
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
            Text(label, style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
            Text(val, style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
          ],
        ),
      ),
    );
  }
}
