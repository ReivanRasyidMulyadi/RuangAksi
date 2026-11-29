/// <code-connect file="Figma" node-id="2601-6061" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class KelolaKontribusiTabPendaftarRelawanScreen extends StatelessWidget {
  const KelolaKontribusiTabPendaftarRelawanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Kelola Kontribusi'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SectionCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Aksi Tanam 1.000 Mangrove & Pesisir',
                      style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
                  const Icon(Icons.keyboard_arrow_down, size: 18),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context)
                        .pushReplacementNamed('/kelola-kontribusi-tab-donasi-barang'),
                    child: Container(
                      height: 38,
                      alignment: Alignment.center,
                      child: Text('Donasi Barang (4)',
                          style: raFont(12.5, FontWeight.w600, DesignTokens.textSecondary)),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 38,
                    decoration: const BoxDecoration(
                      border: Border(
                          bottom: BorderSide(color: Color(0xFF356A3D), width: 2.5)),
                    ),
                    alignment: Alignment.center,
                    child: Text('Pendaftar Relawan (18)',
                        style: raFont(12.5, FontWeight.w700, const Color(0xFF356A3D))),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SectionCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Progres Kuota Relawan',
                          style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                      Text('18 / 30 Diterima',
                          style: raFont(12, FontWeight.w700, const Color(0xFF356A3D))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: const LinearProgressIndicator(
                      value: 0.6,
                      minHeight: 7,
                      backgroundColor: Color(0xFFE5E7EB),
                      color: Color(0xFF356A3D),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _applicantCard(
              context,
              name: 'Farhan Maulana',
              time: '15 menit lalu',
              phone: '+62 812-3456-7890',
              division: 'Divisi: Penanaman Mangrove',
              motivation:
                  '"Saya mahasiswa Biologi Kelautan yang aktif di konservasi pesisir dan siap berkontribusi langsung menanam bakau bersama komunitas."',
            ),
          ],
        ),
      ),
    );
  }

  Widget _applicantCard(
    BuildContext context, {
    required String name,
    required String time,
    required String phone,
    required String division,
    required String motivation,
  }) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFFECFDF3),
                child: Icon(Icons.person, size: 17, color: Color(0xFF356A3D)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                    Text(time, style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('Review Baru',
                    style: raFont(10, FontWeight.w700, const Color(0xFFB45309))),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Kontak WhatsApp: $phone',
              style: raFont(11.5, FontWeight.w600, DesignTokens.textPrimary)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF3),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(division,
                style: raFont(10.5, FontWeight.w700, const Color(0xFF356A3D))),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(motivation,
                style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context)
                      .pushNamed('/kelola-kontribusi-dialog-penolakan-relawan'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: DesignTokens.error,
                    side: const BorderSide(color: Color(0xFFFECACA)),
                  ),
                  child: const Text('✕ Tolak'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pushNamed(
                      '/kelola-kontribusi-konfirmasi-penerimaan-relawan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF356A3D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  child: const Text('✓ Terima'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
