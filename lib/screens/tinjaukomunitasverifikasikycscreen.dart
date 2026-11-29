/// <code-connect file="Figma" node-id="2601-8234" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/supabase_service.dart';
import '../widgets/ruang_aksi_components.dart';

class TinjauKomunitasVerifikasiKycScreen extends StatelessWidget {
  const TinjauKomunitasVerifikasiKycScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  onPressed: () => Navigator.of(context)
                      .pushNamed('/tinjau-komunitas-modal-catatan-revisi'),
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
                    await SupabaseService.updateStatus(
                      'communities',
                      DemoSession.activeModerationId ?? 'KOM-2025-001',
                      'verified',
                    );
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
                'Menunggu Verifikasi KYC • Sisa 38 jam SLA kurasi',
                style: raFont(12, FontWeight.w700, const Color(0xFFB45309)),
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Yayasan Bahari Lestari',
                      style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
                  Text('Jakarta Utara, DKI Jakarta • Lingkungan Hidup & Konservasi',
                      style: raFont(11, FontWeight.w500, const Color(0xFF356A3D))),
                  const SizedBox(height: 8),
                  Text('WhatsApp PIC Resmi: +62 812-9876-5432',
                      style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
                  const SizedBox(height: 4),
                  Text('Alamat Posko: Jl. Pluit Samudra No. 14, RT 02/RW 08, Penjaringan, Jakarta Utara 14450',
                      style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Rekening Bank Resmi Komunitas',
                          style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                      Text('Tervalidasi',
                          style: raFont(11, FontWeight.w700, const Color(0xFF356A3D))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('BCA 8820-192-11',
                      style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
                  Text('YAYASAN BAHARI LESTARI INDONESIA',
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
                      _docCard('KTP Ketua', 'KTP Asli'),
                      const SizedBox(width: 8),
                      _docCard('Swafoto KYC', 'Liveness OK'),
                      const SizedBox(width: 8),
                      _docCard('SK Legalitas', 'AHU-001928'),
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
                  Text('Pencocokan On-Device OCR • AI Kurator',
                      style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '100% Cocok (Identitas Valid)\nNama entitas pada akta resmi dan buku rekening bank dinyatakan selaras dan valid secara sistem.',
                      style: raFont(11.5, FontWeight.w600, const Color(0xFF1E4632)),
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
