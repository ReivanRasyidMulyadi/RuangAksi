/// <code-connect file="Figma" node-id="2601-4104" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../services/local_db_service.dart';
import '../widgets/ruang_aksi_components.dart';

class DaftarkanKomunitasLangkah4TinjauDanPengajuanScreen extends StatefulWidget {
  const DaftarkanKomunitasLangkah4TinjauDanPengajuanScreen({super.key});

  @override
  State<DaftarkanKomunitasLangkah4TinjauDanPengajuanScreen> createState() =>
      _DaftarkanKomunitasLangkah4TinjauDanPengajuanScreenState();
}

class _DaftarkanKomunitasLangkah4TinjauDanPengajuanScreenState
    extends State<DaftarkanKomunitasLangkah4TinjauDanPengajuanScreen> {
  bool _agreed = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Daftarkan Komunitas'),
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
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('← Kembali',
                    style: raFont(13, FontWeight.w600, DesignTokens.textPrimary)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: _agreed
                        ? () async {
                            final draft = DemoSession.communityDraft;
                            await BackendService.submitCommunity(
                              name: draft['name'] ?? '-',
                              category: draft['category'] ?? '-',
                              description: draft['description'] ?? '-',
                              whatsappAdmin: draft['whatsapp'] ?? '-',
                              address: draft['address'] ?? '-',
                              bankName: draft['bankName'] ?? '-',
                              bankAccount: draft['bankAccount'] ?? '-',
                              bankOwner: draft['bankOwner'] ?? '-',
                              ocrName: draft['ocrName'] ?? '',
                              ocrMatch: draft['ocrMatch'] == 'true',
                            );
                            await LocalDbService.clearDraft('community_step1');
                            await LocalDbService.clearDraft('community_step2');
                            DemoSession.communityDraft.clear();
                            if (context.mounted) {
                              Navigator.of(context).pushNamedAndRemoveUntil(
                                '/profil-komunitas-terverifikasi',
                                (route) => route.settings.name == '/profil' || route.isFirst,
                              );
                            }
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF356A3D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Kirim Pengajuan ✈',
                        style: raFont(13.5, FontWeight.w700, Colors.white)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const CommunityStepperHeader(activeStep: 4),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Periksa kembali semua data sebelum mengirimkan pengajuan verifikasi ke tim kurator RuangAksi.',
                      style: raFont(11.5, FontWeight.w500, const Color(0xFF92400E)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Profil Komunitas',
                            style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                        const SizedBox(height: 10),
                        _kv('Nama', DemoSession.communityDraft['name'] ?? '-'),
                        _kv('Kategori', DemoSession.communityDraft['category'] ?? '-'),
                        _kv('WhatsApp', DemoSession.communityDraft['whatsapp'] ?? '-'),
                        _kv('Lokasi', DemoSession.communityDraft['address'] ?? '-'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rekening Penyaluran',
                            style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                        const SizedBox(height: 8),
                        Text(DemoSession.communityDraft['bankName'] ?? '-',
                            style: raFont(12.5, FontWeight.w700, const Color(0xFF356A3D))),
                        Text(
                            '${DemoSession.communityDraft['bankAccount'] ?? '-'} • a.n. ${DemoSession.communityDraft['bankOwner'] ?? '-'}',
                            style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Verifikasi Dokumen',
                            style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                        const SizedBox(height: 8),
                        _docCheck('KTP Terunggah & OCR Cocok'),
                        _docCheck('Swafoto Valid'),
                        _docCheck('SK Legalitas Terlampir'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    value: _agreed,
                    onChanged: (v) => setState(() => _agreed = v ?? false),
                    contentPadding: EdgeInsets.zero,
                    activeColor: const Color(0xFF356A3D),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      'Saya menyatakan bahwa seluruh data yang diberikan adalah benar dan bersedia mematuhi Kode Etik Komunitas RuangAksi.',
                      style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary),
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

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary)),
          Text(v, style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
        ],
      ),
    );
  }

  Widget _docCheck(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 16, color: Color(0xFF356A3D)),
          const SizedBox(width: 8),
          Text(label, style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
        ],
      ),
    );
  }
}
