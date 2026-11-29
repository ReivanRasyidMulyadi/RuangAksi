/// <code-connect file="Figma" node-id="2601-2169" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class DonasiBarangComunityPickUpScreen extends StatefulWidget {
  const DonasiBarangComunityPickUpScreen({super.key});

  @override
  State<DonasiBarangComunityPickUpScreen> createState() =>
      _DonasiBarangComunityPickUpScreenState();
}

class _DonasiBarangComunityPickUpScreenState
    extends State<DonasiBarangComunityPickUpScreen> {
  final _addressCtrl = TextEditingController(
      text: 'Jl. Tebet Barat Raya No. 42, RT 05 / RW 02, Tebet, Jakarta Selatan, DKI Jakarta 12810');
  final _dateCtrl = TextEditingController(text: 'Sabtu, 28 Mar 2026');
  final _timeCtrl = TextEditingController(text: '09:00 - 12:00');
  final _picCtrl = TextEditingController(text: 'Nadya Putri (0812-9876-5432)');
  final _noteCtrl = TextEditingController(
      text: 'Mohon kabari via telepon/WA 30 menit sebelum armada tiba di lokasi.');

  @override
  void dispose() {
    _addressCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _picCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Donasi Barang'),
      bottomNavigationBar: StickyBottomBar(
        topLabel: 'Total Item',
        valueLabel: '2 Jenis • 10 Item',
        buttonText: 'Ajukan Penjemputan',
        onPressed: () {
          if (!FormValidator.validate(context, [
            FormValidator.requiredText(_addressCtrl.text, 'Alamat penjemputan', minLength: 10),
            FormValidator.requiredText(_dateCtrl.text, 'Tanggal penjemputan', minLength: 4),
            FormValidator.requiredText(_timeCtrl.text, 'Jam penjemputan', minLength: 4),
            FormValidator.requiredText(_picCtrl.text, 'Nama & kontak PIC', minLength: 5),
          ])) {
            return;
          }
          Navigator.of(context).pushNamed('/konfirmasi-donasi-barang');
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CampaignMiniCard(),
            const SizedBox(height: 12),
            const LogisticsSummaryCard(title: 'Daftar Barang Bantuan'),
            const SizedBox(height: 12),
            _buildPickUpSection(context),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Catatan untuk Koordinator Armada',
                      style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _noteCtrl,
                    maxLines: 2,
                    style: raFont(12, FontWeight.w400, DesignTokens.textPrimary),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: DesignTokens.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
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

  Widget _buildPickUpSection(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pilih Metode Penyerahan',
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 10),
          _otherOption(
            'Drop-off Langsung',
            'Antar langsung ke posko',
            () => Navigator.of(context).pushReplacementNamed('/donasi-barang-layak-pakai'),
          ),
          const SizedBox(height: 8),
          _otherOption(
            'Kurir Mandiri',
            'Kirim via JNE, J&T, Gosend',
            () => Navigator.of(context).pushReplacementNamed('/donasi-barang-kurir-mandiri'),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF6FBF8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF356A3D), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.radio_button_checked,
                        size: 18, color: Color(0xFF356A3D)),
                    const SizedBox(width: 8),
                    Text('Community Pick-up',
                        style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Khusus area Jabodetabek. Armada relawan melakukan penjemputan rutin setiap hari Selasa, Kamis, dan Sabtu.',
                    style: raFont(11, FontWeight.w500, const Color(0xFF92400E)),
                  ),
                ),
                const SizedBox(height: 10),
                _inputLabel('Alamat Lengkap Penjemputan'),
                TextField(
                  controller: _addressCtrl,
                  maxLines: 2,
                  style: raFont(12, FontWeight.w500, DesignTokens.textPrimary),
                  decoration: _inputDeco(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _inputLabel('Tanggal Penjemputan'),
                          TextField(
                            controller: _dateCtrl,
                            style: raFont(12, FontWeight.w500, DesignTokens.textPrimary),
                            decoration: _inputDeco(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _inputLabel('Sesi Waktu'),
                          TextField(
                            controller: _timeCtrl,
                            style: raFont(12, FontWeight.w500, DesignTokens.textPrimary),
                            decoration: _inputDeco(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _inputLabel('Nama & No. WhatsApp Penanggung Jawab'),
                TextField(
                  controller: _picCtrl,
                  style: raFont(12, FontWeight.w500, DesignTokens.textPrimary),
                  decoration: _inputDeco(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(text, style: raFont(11.5, FontWeight.w600, DesignTokens.textPrimary)),
    );
  }

  InputDecoration _inputDeco() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFDDE3EC)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    );
  }

  Widget _otherOption(String title, String sub, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: DesignTokens.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.radio_button_off, size: 18, color: DesignTokens.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
                  Text(sub, style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
