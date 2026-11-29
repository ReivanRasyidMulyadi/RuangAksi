/// <code-connect file="Figma" node-id="2601-6518" />
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../design_tokens.dart';
import '../services/supabase_service.dart';
import '../widgets/ruang_aksi_components.dart';

class UnggahLaporanTransparansiScreen extends StatefulWidget {
  const UnggahLaporanTransparansiScreen({super.key});

  @override
  State<UnggahLaporanTransparansiScreen> createState() =>
      _UnggahLaporanTransparansiScreenState();
}

class _UnggahLaporanTransparansiScreenState
    extends State<UnggahLaporanTransparansiScreen> {
  final _titleCtrl =
      TextEditingController(text: 'Laporan Penanaman 1.000 Bibit Mangrove Tahap 1');
  final _descCtrl = TextEditingController(
      text: 'Sebanyak 1.000 bibit mangrove jenis Rhizophora berhasil ditanam bersama 30 relawan dan warga pesisir Muara. Dana sebesar Rp 15.000.000 telah disalurkan sepenuhnya untuk pengadaan bibit unggul, perlengkapan tanam, dan konsumsi.');
  final _dateCtrl = TextEditingController(text: '22 Jan 2025');
  final List<Uint8List> _pickedPhotos = [];

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) setState(() => _pickedPhotos.add(bytes));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Unggah Laporan Transparansi'),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFECEFF3))),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: () async {
                if (!FormValidator.validate(context, [
                  FormValidator.requiredText(_titleCtrl.text, 'Judul laporan', minLength: 8),
                  FormValidator.requiredText(_descCtrl.text, 'Ringkasan penyaluran', minLength: 20),
                  FormValidator.requiredText(_dateCtrl.text, 'Tanggal penyaluran', minLength: 4),
                  _pickedPhotos.isEmpty
                      ? 'Unggah minimal 1 foto dokumentasi penyaluran terlebih dahulu'
                      : null,
                ])) {
                  return;
                }
                await SupabaseService.submitTransparencyReport(
                  title: _titleCtrl.text,
                  summary: _descCtrl.text,
                  reportDate: _dateCtrl.text,
                );
                if (context.mounted) {
                  Navigator.of(context)
                      .pushReplacementNamed('/laporan-transparansi-terbit');
                }
              },
              icon: const Icon(Icons.publish_rounded, size: 18),
              label: Text('Terbitkan Laporan',
                  style: raFont(13.5, FontWeight.w700, Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SectionCard(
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
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text('• Selesai',
                            style: raFont(10.5, FontWeight.w700, const Color(0xFF356A3D))),
                      ),
                      Text('Berakhir: 20 Jan 2025',
                          style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Aksi Tanam 1.000 Mangrove & Bersih Pantai Muara',
                      style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _miniBox('30 Relawan', 'Hadir di Lokasi'),
                      const SizedBox(width: 8),
                      _miniBox('Rp 15.000.000', 'Tersalurkan'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 18, color: Color(0xFFB45309)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Unggah maksimal 7 hari setelah aksi berakhir • Sisa waktu: 5 hari lagi',
                      style: raFont(11, FontWeight.w600, const Color(0xFF92400E)),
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
                  _field('Judul Laporan *', _titleCtrl),
                  const SizedBox(height: 12),
                  _field('Deskripsi hasil penyaluran / pelaksanaan *', _descCtrl, maxLines: 4),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Dokumentasi Foto *',
                          style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                      Text('${_pickedPhotos.length}/4 foto',
                          style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (_pickedPhotos.isNotEmpty)
                        ..._pickedPhotos.take(2).map((bytes) => Expanded(
                              child: Container(
                                height: 68,
                                margin: const EdgeInsets.only(right: 8),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.memory(bytes, fit: BoxFit.cover),
                                ),
                              ),
                            ))
                      else ...[
                        _photoThumb(Icons.park_rounded),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: InkWell(
                          onTap: _pickPhoto,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            height: 68,
                            decoration: BoxDecoration(
                              color: DesignTokens.background,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: const Icon(Icons.add_a_photo_outlined,
                                color: DesignTokens.textSecondary),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _field('Tanggal laporan *', _dateCtrl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniBox(String val, String sub) {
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
            Text(val, style: raFont(13, FontWeight.w700, const Color(0xFF356A3D))),
            Text(sub, style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _photoThumb(IconData icon) {
    return Expanded(
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: const Color(0xFFE6F2EC),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: const Color(0xFF356A3D), size: 28),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          style: raFont(12, FontWeight.w500, DesignTokens.textPrimary),
          decoration: InputDecoration(
            filled: true,
            fillColor: DesignTokens.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }
}
