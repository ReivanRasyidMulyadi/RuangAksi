/// <code-connect file="Figma" node-id="2601-2751" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class AksiSayaTabDonasiScreen extends StatefulWidget {
  const AksiSayaTabDonasiScreen({super.key});

  @override
  State<AksiSayaTabDonasiScreen> createState() =>
      _AksiSayaTabDonasiScreenState();
}

class _AksiSayaTabDonasiScreenState extends State<AksiSayaTabDonasiScreen> {
  int _filterIdx = 0;
  final _filters = const ['Semua', 'Donasi Dana', 'Donasi Barang', 'Menunggu'];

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
              _buildVerifiedDanaCard(),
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
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF356A3D),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite_border, size: 15, color: Colors.white),
                  const SizedBox(width: 6),
                  Text('Donasi (3)', style: raFont(12.5, FontWeight.w700, Colors.white)),
                ],
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.of(context)
                  .pushReplacementNamed('/aksi-saya-tab-volunteer'),
              child: SizedBox(
                height: 40,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.groups_outlined,
                        size: 16, color: DesignTokens.textSecondary),
                    const SizedBox(width: 6),
                    Text('Volunteer (3)',
                        style: raFont(12.5, FontWeight.w600, DesignTokens.textSecondary)),
                  ],
                ),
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

  Widget _buildVerifiedDanaCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _chip('Donasi Dana', const Color(0xFFFFF4E5), const Color(0xFFB45309)),
              _chip('Terverifikasi', const Color(0xFFECFDF3), const Color(0xFF356A3D)),
            ],
          ),
          const SizedBox(height: 10),
          Text('Bantu Paket Sembako Keluarga Prasejahtera Pesisir',
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          Text('Yayasan Lentera Asa',
              style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nominal Donasi',
                        style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
                    Text('Rp 50.000',
                        style: raFont(15, FontWeight.w700, const Color(0xFF356A3D))),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Waktu Transaksi',
                        style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
                    Text('18 Mei 2025 • 10:42 WIB',
                        style: raFont(11, FontWeight.w600, DesignTokens.textPrimary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('No. Ref: RA-DN-98421',
                  style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0369A1),
                  side: const BorderSide(color: Color(0xFFBAE6FD)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                child: Text('Lihat Bukti & E-Kwitansi →',
                    style: raFont(11, FontWeight.w600, const Color(0xFF0369A1))),
              ),
            ],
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
