/// <code-connect file="Figma" node-id="2601-4292" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class DaftarkanKomunitasLangkah3VerifikasiIdentitasScreen extends StatelessWidget {
  const DaftarkanKomunitasLangkah3VerifikasiIdentitasScreen({super.key});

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
                    onPressed: () => Navigator.of(context).pushNamed(
                        '/daftarkan-komunitas-langkah4-tinjau-dan-pengajuan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF356A3D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Lanjut ke Tinjauan →',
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
            const CommunityStepperHeader(activeStep: 3),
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
                      'Verifikasi identitas diperlukan demi menjaga transparansi donasi dan akuntabilitas aksi sosial publik.',
                      style: raFont(11.5, FontWeight.w500, const Color(0xFF92400E)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _docHeader('Foto KTP Penanggung Jawab', 'Wajib'),
                        const SizedBox(height: 8),
                        _uploadedFileBox('KTP_BudiSantoso.jpg', '2.4 MB • Kualitas Gambar Bagus'),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Verifikasi Otomatis (On-Device OCR)',
                                  style: raFont(11.5, FontWeight.w700, const Color(0xFF356A3D))),
                              const SizedBox(height: 6),
                              Text('Nama terbaca OCR: BUDI SANTOSO (Cocok)',
                                  style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                              Text('Nama pemilik rekening: Budi Santoso (BCA - **8291)',
                                  style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _docHeader('Swafoto Memegang KTP', 'Wajib'),
                        const SizedBox(height: 8),
                        _uploadedFileBox('Selfie_Valid_Budi.jpg', '3.1 MB • Siap diverifikasi'),
                        const SizedBox(height: 8),
                        Text('• Wajah Anda jelas terlihat tanpa kacamata hitam\n• Tulisan dan angka KTP terbaca tajam',
                            style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _docHeader('Legalitas Komunitas', 'Opsional'),
                        const SizedBox(height: 8),
                        _uploadedFileBox('SK_Komunitas_Hijau_Lestari.pdf',
                            '1.82 MB • Dokumen sah terlampir'),
                      ],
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

  Widget _docHeader(String title, String badge) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: badge == 'Wajib' ? const Color(0xFFECFDF3) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(badge,
              style: raFont(10.5, FontWeight.w700,
                  badge == 'Wajib' ? const Color(0xFF356A3D) : DesignTokens.textSecondary)),
        ),
      ],
    );
  }

  Widget _uploadedFileBox(String name, String meta) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: DesignTokens.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_outlined, color: Color(0xFF356A3D)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                Text(meta, style: raFont(10.5, FontWeight.w500, const Color(0xFF356A3D))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
