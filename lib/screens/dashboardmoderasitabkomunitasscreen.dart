/// <code-connect file="Figma" node-id="2601-6916" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/moderasi_shared.dart';
import '../widgets/ruang_aksi_components.dart';

class DashboardModerasiTabKomunitasScreen extends StatelessWidget {
  const DashboardModerasiTabKomunitasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const ModerasiHeader(activeTab: 0, title: 'Halo, Tim Moderator'),
              const SizedBox(height: 14),
              _communityCard(
                context,
                name: 'Yayasan Bahari Lestari',
                loc: 'Jakarta Utara, DKI Jakarta',
                pic: 'Budi Santoso (Ketua) • 24 Jan 2025',
                desc: 'Fokus pada konservasi mangrove dan pemberdayaan nelayan pesisir Teluk Jakarta.',
                docs: const ['KTP Ketua', 'Akta Kemenkumham', 'Rekening Bank Yayasan'],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _communityCard(
    BuildContext context, {
    required String name,
    required String loc,
    required String pic,
    required String desc,
    required List<String> docs,
  }) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFFECFDF3),
                child: Icon(Icons.groups, size: 18, color: Color(0xFF356A3D)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                    Text(loc, style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('Menunggu',
                    style: raFont(10, FontWeight.w700, const Color(0xFFB45309))),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Diajukan oleh: $pic',
              style: raFont(11, FontWeight.w600, DesignTokens.textPrimary)),
          const SizedBox(height: 4),
          Text(desc, style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: docs
                .map((d) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2FE),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(d,
                          style: raFont(10, FontWeight.w600, const Color(0xFF0369A1))),
                    ))
                .toList(),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context)
                  .pushNamed('/tinjau-komunitas-verifikasi-kyc'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('Tinjau Berkas & Kurasi →',
                  style: raFont(12.5, FontWeight.w700, Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
