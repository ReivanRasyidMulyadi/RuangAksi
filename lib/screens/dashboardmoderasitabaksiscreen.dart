/// <code-connect file="Figma" node-id="2601-6619" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/moderasi_shared.dart';
import '../widgets/ruang_aksi_components.dart';

class DashboardModerasiTabAksiScreen extends StatelessWidget {
  const DashboardModerasiTabAksiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const ModerasiHeader(activeTab: 1, title: 'Antrean Moderasi Aksi'),
              const SizedBox(height: 14),
              _actionCard(
                context,
                tag: 'Volunteer + Lapangan',
                title: 'Aksi Tanam 1.000 Mangrove & Konservasi Muara',
                org: 'Komunitas Hijau Lestari',
                meta: 'Target: 30 relawan • 15 Feb 2025 • Ekowisata Mangrove PIK',
                note: 'Draf proposal diselaraskan dengan bantuan Gemini AI',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionCard(
    BuildContext context, {
    required String tag,
    required String title,
    required String org,
    required String meta,
    required String note,
  }) {
    return SectionCard(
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
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(tag,
                    style: raFont(10, FontWeight.w700, const Color(0xFF356A3D))),
              ),
              Text('Menunggu Kurasi',
                  style: raFont(10.5, FontWeight.w700, const Color(0xFFB45309))),
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
          Text(org, style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary)),
          const SizedBox(height: 8),
          Text(meta, style: raFont(11, FontWeight.w500, DesignTokens.textPrimary)),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(note,
                style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed('/tinjau-pengajuan-aksi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('Kurasi Proposal Aksi →',
                  style: raFont(12.5, FontWeight.w700, Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
