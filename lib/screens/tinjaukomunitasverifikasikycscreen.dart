/// <code-connect file="Figma" node-id="2601-8234" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/backend_service.dart';
import '../widgets/ruang_aksi_components.dart';

class TinjauKomunitasVerifikasiKycScreen extends StatelessWidget {
  const TinjauKomunitasVerifikasiKycScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> item = args is Map<String, dynamic>
        ? args
        : (DemoSession.activeModerationItem ?? {});

    final id = (item['id'] ?? item['community_id'] ?? DemoSession.activeModerationId ?? '').toString();
    final name = (item['nama_komunitas'] ?? item['name'] ?? '-').toString();
    final cat = (item['kategori'] ?? '-').toString();
    final loc = (item['alamat_posko'] ?? item['loc'] ?? '-').toString();
    final wa = (item['no_wa_komunitas'] ?? '-').toString();
    final bankName = (item['bank_atau_ewallet'] ?? '-').toString();
    final bankAcc = (item['nomor_rekening'] ?? '-').toString();
    final bankOwner = (item['nama_pemilik_rekening'] ?? '-').toString();
    final ocrName = (item['ocr_nama_terbaca'] ?? '').toString();
    final ocrMatch = item['ocr_match'] == true;

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Tinjau Berkas Komunitas'),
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
                  onPressed: () => Navigator.of(context).pushNamed(
                    '/tinjau-komunitas-modal-catatan-revisi',
                    arguments: item,
                  ),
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
                  onPressed: () async {
                    if (id.isNotEmpty) {
                      await BackendService.updateStatus('communities', id, 'verified');
                    }
                    if (context.mounted) {
                      Navigator.of(context).pushReplacementNamed(
                          '/dashboard-moderasi-tab-komunitas');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF356A3D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('✓ Setujui Komunitas'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Menunggu Verifikasi KYC • ID: ${id.isEmpty ? '-' : id}',
                style: raFont(12, FontWeight.w700, const Color(0xFFB45309)),
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
                  Text(cat, style: raFont(11, FontWeight.w500, const Color(0xFF356A3D))),
                  const SizedBox(height: 8),
                  Text('WhatsApp PIC Resmi: $wa',
                      style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
                  const SizedBox(height: 4),
                  Text('Alamat Posko: $loc',
                      style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rekening Penyaluran Komunitas',
                      style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 8),
                  Text('$bankName • $bankAcc',
                      style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
                  Text('a.n. $bankOwner',
                      style: raFont(11.5, FontWeight.w600, DesignTokens.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dokumen Legalitas & Identitas Privat',
                      style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _docCard('KTP Ketua', 'Terlampir'),
                      const SizedBox(width: 8),
                      _docCard('Swafoto KYC', 'Terlampir'),
                      const SizedBox(width: 8),
                      _docCard('Legalitas', 'Sesuai Berkas'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hasil Pemindaian OCR On-Device',
                      style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: ocrMatch ? const Color(0xFFECFDF3) : const Color(0xFFFFF8E6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      ocrName.isEmpty
                          ? 'Belum ada teks KTP terbaca otomatis. Silakan verifikasi manual.'
                          : '${ocrMatch ? 'Cocok dengan nama pemilik rekening' : 'Perlu pengecekan kesesuaian'}\nTeks KTP: $ocrName',
                      style: raFont(
                        11.5,
                        FontWeight.w600,
                        ocrMatch ? const Color(0xFF1E4632) : const Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _docCard(String title, String sub) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: DesignTokens.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            const Icon(Icons.description_outlined, color: Color(0xFF356A3D)),
            const SizedBox(height: 4),
            Text(title, style: raFont(11, FontWeight.w700, DesignTokens.textPrimary)),
            Text(sub, style: raFont(9.5, FontWeight.w500, const Color(0xFF356A3D))),
          ],
        ),
      ),
    );
  }
}
