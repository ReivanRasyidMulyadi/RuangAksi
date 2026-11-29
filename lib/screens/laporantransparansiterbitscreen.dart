/// <code-connect file="Figma" node-id="2601-6462" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class LaporanTransparansiTerbitScreen extends StatelessWidget {
  const LaporanTransparansiTerbitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF3),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFB7E4C7), width: 2),
                ),
                child: const Icon(Icons.check_rounded, size: 36, color: Color(0xFF356A3D)),
              ),
              const SizedBox(height: 16),
              Text('Laporan Transparansi Diterbitkan!',
                  textAlign: TextAlign.center,
                  style: raFont(18, FontWeight.w700, DesignTokens.textPrimary)),
              const SizedBox(height: 6),
              Text(
                'Terima kasih telah menjaga akuntabilitas dan kepercayaan donatur serta relawan RuangAksi.',
                textAlign: TextAlign.center,
                style: raFont(12, FontWeight.w400, DesignTokens.textSecondary),
              ),
              const SizedBox(height: 18),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2FE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.visibility_outlined,
                              size: 14, color: Color(0xFF0369A1)),
                          const SizedBox(width: 6),
                          Text('Laporan tampil di tab Kabar & Transparansi',
                              style: raFont(11, FontWeight.w600, const Color(0xFF0369A1))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Laporan Penanaman 1.000 Bibit Mangrove Tahap 1',
                        style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
                    const SizedBox(height: 6),
                    Text('Diterbitkan: 22 Jan 2025 • 2 Foto Dokumentasi Terlampir',
                        style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 76,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6F2EC),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.groups, size: 32, color: Color(0xFF356A3D)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            height: 76,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6F2EC),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.park, size: 32, color: Color(0xFF356A3D)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context)
                      .pushReplacementNamed('/detail-kegiatan-volunteer'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF356A3D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Lihat Kabar & Transparansi →',
                      style: raFont(13.5, FontWeight.w700, Colors.white)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context)
                      .pushReplacementNamed('/kelola-komunitas-saya-tampilan-rapi'),
                  child: Text('Kembali ke Kelola Komunitas',
                      style: raFont(13, FontWeight.w600, DesignTokens.textPrimary)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
