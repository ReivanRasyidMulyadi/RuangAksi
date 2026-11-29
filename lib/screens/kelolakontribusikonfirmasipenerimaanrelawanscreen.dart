/// <code-connect file="Figma" node-id="2601-5698" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class KelolaKontribusiKonfirmasiPenerimaanRelawanScreen extends StatelessWidget {
  const KelolaKontribusiKonfirmasiPenerimaanRelawanScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  'Konfirmasi penerimaan Farhan Maulana untuk bergabung dalam kegiatan "Aksi Tanam 1.000 Mangrove".',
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
                          Text('• Penanaman Mangrove',
                              style: raFont(11.5, FontWeight.w700, const Color(0xFF356A3D))),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Kuota setelah diterima',
                              style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                          Text('19 / 30 Relawan',
                              style: raFont(11.5, FontWeight.w700, DesignTokens.textPrimary)),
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
                    'Otomatisasi: Tautan Grup WhatsApp resmi akan terbuka dan dikirimkan ke kontak Farhan.',
                    style: raFont(11, FontWeight.w500, const Color(0xFF92400E)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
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
