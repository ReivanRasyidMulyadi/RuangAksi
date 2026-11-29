/// <code-connect file="Figma" node-id="2601-7972" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/supabase_service.dart';
import '../widgets/ruang_aksi_components.dart';

class TinjauPengajuanAksiModalKonfirmasiPersetujuanScreen
    extends StatelessWidget {
  const TinjauPengajuanAksiModalKonfirmasiPersetujuanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4B5563),
      appBar: const RuangAksiAppBar(title: 'Tinjau Proposal Aksi'),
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
                  child: Icon(Icons.check_circle, color: Color(0xFF356A3D), size: 28),
                ),
                const SizedBox(height: 12),
                Text('Setujui Pengajuan Aksi?',
                    style: raFont(16, FontWeight.w700, DesignTokens.textPrimary)),
                const SizedBox(height: 6),
                Text(
                  'Aksi "Aksi Tanam 1.000 Mangrove & Konservasi Muara Angke" oleh Yayasan Bahari Lestari akan langsung dipublikasikan ke halaman Beranda.',
                  textAlign: TextAlign.center,
                  style: raFont(12, FontWeight.w400, DesignTokens.textSecondary),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: DesignTokens.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _row('ID Aksi', 'AKS-2025-0182'),
                      _row('Target Donasi', 'Rp 25.000.000'),
                      _row('Target Relawan', '30 Relawan'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () async {
                      await SupabaseService.updateStatus(
                        'campaigns',
                        DemoSession.activeModerationId ?? 'AKS-2025-0182',
                        'active',
                      );
                      if (context.mounted) {
                        Navigator.of(context)
                            .pushReplacementNamed('/dashboard-moderasi-tab-aksi');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF356A3D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text('✓ Ya, Setujui & Publikasikan',
                        style: raFont(13, FontWeight.w700, Colors.white)),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Batal'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
          Text(v, style: raFont(11.5, FontWeight.w700, DesignTokens.textPrimary)),
        ],
      ),
    );
  }
}
