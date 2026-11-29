/// <code-connect file="Figma" node-id="2601-5832" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/supabase_service.dart';
import '../widgets/ruang_aksi_components.dart';

class KelolaKontribusiTabDonasiBarangScreen extends StatefulWidget {
  const KelolaKontribusiTabDonasiBarangScreen({super.key});

  @override
  State<KelolaKontribusiTabDonasiBarangScreen> createState() =>
      _KelolaKontribusiTabDonasiBarangScreenState();
}

class _KelolaKontribusiTabDonasiBarangScreenState
    extends State<KelolaKontribusiTabDonasiBarangScreen> {
  int _filterIdx = 0;
  final _filters = const ['Semua (4)', 'Menunggu Verifikasi (3)', 'Diterima (1)'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Kelola Kontribusi'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDropdownHeader(),
            const SizedBox(height: 12),
            _buildTabSwitcher(context),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_filters.length, (i) {
                  final active = _filterIdx == i;
                  return GestureDetector(
                    onTap: () => setState(() => _filterIdx = i),
                    child: Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: active ? const Color(0xFF356A3D) : Colors.white,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(_filters[i],
                          style: raFont(11, FontWeight.w600,
                              active ? Colors.white : DesignTokens.textSecondary)),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),
            _donorGoodsCard(
              initials: 'RA',
              name: 'Rian Ardiansyah',
              time: 'Hari ini, 10:15 WIB',
              method: 'Drop-off Posko',
              methodColor: const Color(0xFF0369A1),
              itemTitle: '3 Dus Buku Pelajaran SMP',
              itemDesc: '45 Buku Pelajaran & Ensiklopedia • 1 Set Alat Tulis Sekolah • Kondisi Sangat Baik (85-90%)',
              note: 'Dititipkan di Posko Menteng - Diterima Relawan jaga',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownHeader() {
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Pengumpulan 500 Buku & Sembako Pesisir',
              style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
          const Icon(Icons.keyboard_arrow_down, size: 18),
        ],
      ),
    );
  }

  Widget _buildTabSwitcher(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 38,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFF356A3D), width: 2.5)),
            ),
            alignment: Alignment.center,
            child: Text('Donasi Barang (4)',
                style: raFont(12.5, FontWeight.w700, const Color(0xFF356A3D))),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.of(context)
                .pushReplacementNamed('/kelola-kontribusi-tab-pendaftar-relawan'),
            child: Container(
              height: 38,
              alignment: Alignment.center,
              child: Text('Pendaftar Relawan (18)',
                  style: raFont(12.5, FontWeight.w600, DesignTokens.textSecondary)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _donorGoodsCard({
    required String initials,
    required String name,
    required String time,
    required String method,
    required Color methodColor,
    required String itemTitle,
    required String itemDesc,
    required String note,
  }) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFFECFDF3),
                child: Text(initials,
                    style: raFont(11, FontWeight.w700, const Color(0xFF356A3D))),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
                    Text(time, style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: methodColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(method, style: raFont(10, FontWeight.w700, methodColor)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(itemTitle, style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 3),
          Text(itemDesc, style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(note, style: raFont(10.5, FontWeight.w600, DesignTokens.textPrimary)),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    await SupabaseService.updateStatus('donations', 'demo-1', 'rejected');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Donasi barang ditolak')),
                      );
                    }
                  },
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
                  onPressed: () async {
                    await SupabaseService.updateStatus('donations', 'demo-1', 'verified');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Donasi barang dikonfirmasi diterima!')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF356A3D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  child: const Text('✓ Konfirmasi Diterima'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
