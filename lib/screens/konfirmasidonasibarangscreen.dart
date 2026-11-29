/// <code-connect file="Figma" node-id="2601-1788" />
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class KonfirmasiDonasiBarangScreen extends StatelessWidget {
  const KonfirmasiDonasiBarangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Konfirmasi Pengiriman'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF3),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFB7E4C7), width: 2),
              ),
              child: const Icon(Icons.inventory_2_rounded,
                  size: 30, color: Color(0xFF356A3D)),
            ),
            const SizedBox(height: 14),
            Text('Donasi Barang Diajukan!',
                style: raFont(18, FontWeight.w700, DesignTokens.textPrimary)),
            const SizedBox(height: 6),
            Text(
              'Terima kasih atas kebaikan Anda. Tim logistik posko sedang meninjau kondisi barang dan jadwal penyerahan.',
              textAlign: TextAlign.center,
              style: raFont(12, FontWeight.w400, DesignTokens.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E5),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text('• MENUNGGU KONFIRMASI',
                  style: raFont(10.5, FontWeight.w700, const Color(0xFFB45309))),
            ),
            const SizedBox(height: 16),
            _buildDonationReceiptCard(context),
            const SizedBox(height: 14),
            _buildNextStepsCard(),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).pushReplacementNamed('/aksi-saya-tab-donasi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF356A3D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Lihat Aksi Saya',
                        style: raFont(13.5, FontWeight.w600, Colors.white)),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward, size: 16, color: Colors.white),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.of(context).pushReplacementNamed('/beranda'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFDDE3EC)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Kembali ke Beranda',
                    style: raFont(13, FontWeight.w600, DesignTokens.textPrimary)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonationReceiptCard(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('KODE DONASI',
                      style: raFont(10, FontWeight.w600, DesignTokens.textSecondary)),
                  Text('RNA-BRG-20260318-104',
                      style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
                ],
              ),
              IconButton(
                onPressed: () {
                  Clipboard.setData(
                      const ClipboardData(text: 'RNA-BRG-20260318-104'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kode donasi disalin')),
                  );
                },
                icon: const Icon(Icons.copy, size: 18, color: Color(0xFF356A3D)),
              ),
            ],
          ),
          const Divider(height: 20),
          Text('Program Kampanye',
              style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
          const SizedBox(height: 2),
          Text('Bantu Paket Sembako Keluarga Prasejahtera Pesisir',
              style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
          Text('Yayasan Lentera Asa • Muara Gembong',
              style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
          const SizedBox(height: 12),
          Text('Metode Penyerahan',
              style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
          const SizedBox(height: 2),
          Text('Drop-off Langsung ke Posko',
              style: raFont(12.5, FontWeight.w700, const Color(0xFF356A3D))),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Beras Premium',
                  style: raFont(12, FontWeight.w500, DesignTokens.textPrimary)),
              Text('4 Karung (20 kg)',
                  style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Minyak Goreng Higienis',
                  style: raFont(12, FontWeight.w500, DesignTokens.textPrimary)),
              Text('6 Botol (6 Liter)',
                  style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
            ],
          ),
          const Divider(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Kuantitas',
                  style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
              Text('10 Unit',
                  style: raFont(13.5, FontWeight.w700, const Color(0xFF356A3D))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNextStepsCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.assignment_turned_in_outlined,
                  size: 18, color: Color(0xFF356A3D)),
              const SizedBox(width: 8),
              Text('Langkah Penyerahan Barang',
                  style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          _step('1', 'Simpan Kode Donasi RNA-BRG-20260318-104 untuk verifikasi tugas oleh petugas posko.'),
          const SizedBox(height: 8),
          _step('2', 'Pastikan kemasan sudah rapi, terbungkus aman sebelum diserahkan.'),
          const SizedBox(height: 8),
          _step('3', 'Estimasi waktu drop-off mulai pukul 08:00 - 18:00 WIB.'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Lokasi Posko Tujuan',
                    style: raFont(10.5, FontWeight.w600, DesignTokens.textSecondary)),
                Text('Balai Warga RW 04, Muara Gembong, Bekasi',
                    style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _step(String num, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 10,
          backgroundColor: const Color(0xFFECFDF3),
          child: Text(num,
              style: raFont(10.5, FontWeight.w700, const Color(0xFF356A3D))),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary)),
        ),
      ],
    );
  }
}
