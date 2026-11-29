/// <code-connect file="Figma" node-id="2601-7539" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class TinjauPengajuanAksiScreen extends StatelessWidget {
  const TinjauPengajuanAksiScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  onPressed: () => Navigator.of(context).pop(),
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
                      '/tinjau-pengajuan-aksi-modal-konfirmasi-persetujuan'),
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
                Text('ID Aksi: AKS-2025-0182',
                    style: raFont(11, FontWeight.w600, DesignTokens.textSecondary)),
                Text('Menunggu Kurasi',
                    style: raFont(11, FontWeight.w700, const Color(0xFFB45309))),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('TENGGAT WAKTU KURASI\nSisa 14 Jam 22 Menit',
                      style: raFont(11.5, FontWeight.w700, const Color(0xFF92400E))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text('Prioritas Tinggi',
                        style: raFont(10, FontWeight.w700, DesignTokens.error)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Yayasan Bahari Lestari',
                      style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
                  Text('Jakarta Utara, DKI Jakarta',
                      style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Ketua PIC: Budi Santoso',
                          style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
                      Text('Chat PIC ↗',
                          style: raFont(11.5, FontWeight.w700, const Color(0xFF356A3D))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('BCA 8820-192-11 • A.N. YAYASAN BAHARI LESTARI INDONESIA',
                      style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Aksi Tanam 1.000 Mangrove & Konservasi Muara Angke',
                      style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _targetBox('Target Donasi', 'Rp 25.000.000'),
                      const SizedBox(width: 8),
                      _targetBox('Target Relawan', '30 Relawan'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Ringkasan Proposal',
                      style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 4),
                  Text(
                    'Muara Angke membutuhkan restorasi sabuk hijau mendesak untuk mencegah intrusi air asin serta abrasi bibir teluk. Program ini menargetkan penanaman 1.000 bibit Rhizophora mucronata.',
                    style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Text('Rencana Alokasi Anggaran (RAB) • Transparansi 100%',
                      style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(flex: 6, child: Container(height: 8, color: const Color(0xFF356A3D))),
                      Expanded(flex: 2, child: Container(height: 8, color: const Color(0xFFD97706))),
                      Expanded(flex: 2, child: Container(height: 8, color: const Color(0xFF0284C7))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('• 60% Bibit Bakau   • 20% Konsumsi   • 20% Logistik',
                      style: raFont(10.5, FontWeight.w600, DesignTokens.textSecondary)),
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
