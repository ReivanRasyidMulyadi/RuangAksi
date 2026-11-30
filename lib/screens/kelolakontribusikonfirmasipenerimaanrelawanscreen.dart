/// <code-connect file="Figma" node-id="2601-5698" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../widgets/ruang_aksi_components.dart';

class KelolaKontribusiKonfirmasiPenerimaanRelawanScreen extends StatelessWidget {
  const KelolaKontribusiKonfirmasiPenerimaanRelawanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> item = args is Map<String, dynamic>
        ? args
        : (DemoSession.activeModerationItem ?? {});

    final regId = (item['reg_id'] ?? item['id'] ?? '').toString();
    final actionId = (item['action_id'] ?? '').toString();
    final name = (item['volunteer_name'] ?? 'Calon Relawan').toString();
    final title = (item['title'] ?? 'Kegiatan Relawan').toString();
    final division = (item['divisi_pilihan'] ?? item['division'] ?? '-').toString();
    final accepted = ((item['acceptedCount'] ?? 0) as num).toInt() + 1;
    final maxQuota = ((item['maxQuota'] ?? 0) as num).toInt();

    return Scaffold(
      backgroundColor: const Color(0xFF4B5563),
      appBar: const RuangAksiAppBar(title: 'Kelola Kontribusi'),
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
                  child: Icon(Icons.person_add_alt_1_rounded,
                      color: Color(0xFF356A3D), size: 26),
                ),
                const SizedBox(height: 12),
                Text('Terima Relawan Ini?',
                    style: raFont(16, FontWeight.w700, DesignTokens.textPrimary)),
                const SizedBox(height: 6),
                Text(
                  'Konfirmasi penerimaan $name untuk bergabung dalam kegiatan "$title".',
                  textAlign: TextAlign.center,
                  style: raFont(12, FontWeight.w400, DesignTokens.textSecondary),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: DesignTokens.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Divisi',
                              style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                          Text(division,
                              style: raFont(11.5, FontWeight.w700, const Color(0xFF356A3D))),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Kuota setelah diterima',
                              style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                          Text(
                            maxQuota > 0 ? '$accepted / $maxQuota Relawan' : '$accepted Relawan',
                            style: raFont(11.5, FontWeight.w700, DesignTokens.textPrimary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Setelah diterima, tautan Grup WhatsApp kegiatan akan terbuka otomatis pada halaman Aksi Saya milik relawan.',
                    style: raFont(11, FontWeight.w500, const Color(0xFF92400E)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (regId.isNotEmpty) {
                        await BackendService.updateVolunteerStatus(
                          regId: regId,
                          status: 'diterima',
                          actionId: actionId,
                        );
                      }
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF356A3D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text('✓ Ya, Terima Relawan',
                        style: raFont(13, FontWeight.w700, Colors.white)),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Batal',
                        style: raFont(12.5, FontWeight.w600, DesignTokens.textPrimary)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
