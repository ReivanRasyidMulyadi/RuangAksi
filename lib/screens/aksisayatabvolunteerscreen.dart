/// <code-connect file="Figma" node-id="2601-2967" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class AksiSayaTabVolunteerScreen extends StatefulWidget {
  const AksiSayaTabVolunteerScreen({super.key});

  @override
  State<AksiSayaTabVolunteerScreen> createState() =>
      _AksiSayaTabVolunteerScreenState();
}

class _AksiSayaTabVolunteerScreenState
    extends State<AksiSayaTabVolunteerScreen> {
  int _filterIdx = 0;
  final _filters = const ['Semua', 'Diterima (1)', 'Menunggu (1)', 'Ditolak (1)'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      bottomNavigationBar: const RuangAksiBottomNav(currentIndex: 1),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildTopHeader(),
              const SizedBox(height: 14),
              _buildTabSwitcher(context),
              const SizedBox(height: 12),
              _buildFilters(),
              const SizedBox(height: 14),
              _buildAcceptedCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset('assets/images/logo_ruangaksi.png', width: 28, height: 28),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('RuangAksi', style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
            Text('Aksi Nyata Bersama',
                style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
          ],
        ),
        const Spacer(),
        const Icon(Icons.search, size: 20, color: DesignTokens.textPrimary),
        const SizedBox(width: 12),
        const Icon(Icons.notifications_none, size: 20, color: DesignTokens.textPrimary),
        const SizedBox(width: 12),
        const CircleAvatar(
          radius: 15,
          backgroundColor: Color(0xFF356A3D),
          child: Icon(Icons.person, size: 16, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildTabSwitcher(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF1F4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.of(context)
                  .pushReplacementNamed('/aksi-saya-tab-donasi'),
              child: SizedBox(
                height: 40,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.favorite_border,
                        size: 15, color: DesignTokens.textSecondary),
                    const SizedBox(width: 6),
                    Text('Donasi (3)',
                        style: raFont(12.5, FontWeight.w600, DesignTokens.textSecondary)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF356A3D),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.groups_rounded, size: 16, color: Colors.white),
                  const SizedBox(width: 6),
                  Text('Volunteer (3)', style: raFont(12.5, FontWeight.w700, Colors.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_filters.length, (i) {
          final active = _filterIdx == i;
          return GestureDetector(
            onTap: () => setState(() => _filterIdx = i),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: active ? const Color(0xFF356A3D) : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: active ? const Color(0xFF356A3D) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Text(
                _filters[i],
                style: raFont(11, FontWeight.w600,
                    active ? Colors.white : DesignTokens.textSecondary),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildAcceptedCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _chip('SDG 13: Iklim', const Color(0xFFFFF4E5), const Color(0xFFB45309)),
              _chip('Diterima', const Color(0xFFECFDF3), const Color(0xFF356A3D)),
            ],
          ),
          const SizedBox(height: 10),
          Text('Aksi Tanam 1.000 Mangrove & Bersih Pantai Muara',
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          Text('Komunitas Hijau Lestari',
              style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Penugasan:',
                        style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                    _chip('Divisi Logistik', const Color(0xFFECFDF3), const Color(0xFF356A3D)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Minggu, 18 Mei 2025 • 07.30 - 13.00 WIB',
                    style: raFont(11, FontWeight.w500, DesignTokens.textPrimary)),
                Text('Kawasan Ekowisata Mangrove PIK, Jakarta Utara',
                    style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.chat_rounded, size: 16),
              label: Text('Gabung Grup WhatsApp Relawan',
                  style: raFont(12.5, FontWeight.w700, Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: raFont(10.5, FontWeight.w700, fg)),
    );
  }
}
