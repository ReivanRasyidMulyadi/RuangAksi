/// <code-connect file="Figma" node-id="2601-4292" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class DaftarkanKomunitasLangkah3VerifikasiIdentitasScreen extends StatefulWidget {
  const DaftarkanKomunitasLangkah3VerifikasiIdentitasScreen({super.key});

  @override
  State<DaftarkanKomunitasLangkah3VerifikasiIdentitasScreen> createState() =>
      _DaftarkanKomunitasLangkah3VerifikasiIdentitasScreenState();
}

class _DaftarkanKomunitasLangkah3VerifikasiIdentitasScreenState
    extends State<DaftarkanKomunitasLangkah3VerifikasiIdentitasScreen> {
  PickedPhoto? _ktpPhoto;
  PickedPhoto? _selfiePhoto;
  PickedPhoto? _skPhoto;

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
                    onPressed: () {
                      if (!FormValidator.validate(context, [
                        _ktpPhoto == null ? 'Unggah foto KTP penanggung jawab terlebih dahulu' : null,
                        _selfiePhoto == null ? 'Unggah foto selfie bersama KTP terlebih dahulu' : null,
                      ])) {
                        return;
                      }
                      Navigator.of(context).pushNamed(
                          '/daftarkan-komunitas-langkah4-tinjau-dan-pengajuan');
                    },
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
                        _uploadedFileBox(
                          _ktpPhoto?.name ?? 'KTP_BudiSantoso.jpg',
                          _ktpPhoto != null
                              ? 'Foto baru dipilih • Siap diupload'
                              : 'Ketuk untuk pilih foto KTP',
                          _ktpPhoto,
                          () async {
                            final p = await pickPhotoFromGallery();
                            if (p != null && mounted) setState(() => _ktpPhoto = p);
                          },
                        ),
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
                        _uploadedFileBox(
                          _selfiePhoto?.name ?? 'Selfie_Valid_Budi.jpg',
                          _selfiePhoto != null
                              ? 'Swafoto baru dipilih • Siap diverifikasi'
                              : 'Ketuk untuk pilih swafoto KTP',
                          _selfiePhoto,
                          () async {
                            final p = await pickPhotoFromGallery();
                            if (p != null && mounted) setState(() => _selfiePhoto = p);
                          },
                        ),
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
                        _uploadedFileBox(
                          _skPhoto?.name ?? 'SK_Komunitas_Hijau_Lestari.pdf',
                          _skPhoto != null
                              ? 'Berkas dipilih • Siap diupload'
                              : 'Ketuk untuk pilih foto/dokumen SK',
                          _skPhoto,
                          () async {
                            final p = await pickPhotoFromGallery();
                            if (p != null && mounted) setState(() => _skPhoto = p);
                          },
                        ),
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

  Widget _uploadedFileBox(
      String name, String meta, PickedPhoto? photo, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: DesignTokens.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            if (photo != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.memory(photo.bytes,
                    width: 34, height: 34, fit: BoxFit.cover),
              )
            else
              const Icon(Icons.upload_file_rounded, color: Color(0xFF356A3D)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                  Text(meta,
                      style: raFont(10.5, FontWeight.w500, const Color(0xFF356A3D))),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: DesignTokens.textSecondary),
          ],
        ),
      ),
    );
  }
}
