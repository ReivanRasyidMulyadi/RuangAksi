/// <code-connect file="Figma" node-id="2601-7763" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/supabase_service.dart';
import '../widgets/ruang_aksi_components.dart';

class ValidasiBuktiTransferScreen extends StatefulWidget {
  const ValidasiBuktiTransferScreen({super.key});

  @override
  State<ValidasiBuktiTransferScreen> createState() =>
      _ValidasiBuktiTransferScreenState();
}

class _ValidasiBuktiTransferScreenState
    extends State<ValidasiBuktiTransferScreen> {
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Validasi Bukti Transfer'),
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
                  onPressed: () async {
                    if (!FormValidator.validate(context, [
                      FormValidator.requiredText(_noteCtrl.text, 'Alasan penolakan', minLength: 5),
                    ])) {
                      return;
                    }
                    await SupabaseService.updateStatus(
                      'donations',
                      DemoSession.activeModerationId ?? 'TRX-20250124-8891',
                      'rejected',
                    );
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: DesignTokens.error,
                    side: const BorderSide(color: Color(0xFFFECACA)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('✕ Tolak'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    await SupabaseService.updateStatus(
                      'donations',
                      DemoSession.activeModerationId ?? 'TRX-20250124-8891',
                      'verified',
                    );
                    if (context.mounted) {
                      Navigator.of(context).pushReplacementNamed(
                          '/dashboard-moderasi-tab-donasi-dana');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF356A3D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('✓ Setujui Donasi'),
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
                Text('ID TRANSAKSI: TRX-20250124-8891',
                    style: raFont(11, FontWeight.w700, DesignTokens.textPrimary)),
                Text('• Menunggu Validasi',
                    style: raFont(10.5, FontWeight.w700, const Color(0xFFB45309))),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF356A3D),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Progres kampanye & mutasi sistem diperbarui otomatis begitu bukti terkonfirmasi valid.',
                style: raFont(11.5, FontWeight.w500, Colors.white),
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rian Ardiansyah (Donatur Publik)',
                      style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                  Text('24 Jan 2025 • 14:28:12 WIB',
                      style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
                  const Divider(height: 18),
                  Text('Aksi Tanam 1.000 Mangrove & Konservasi...',
                      style: raFont(12.5, FontWeight.w700, const Color(0xFF356A3D))),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Rp 250.000',
                          style: raFont(18, FontWeight.w700, const Color(0xFF356A3D))),
                      Text('BCA Manual (TF)',
                          style: raFont(11.5, FontWeight.w600, DesignTokens.textSecondary)),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Pratinjau Struk Transfer',
                          style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                      Text('Integritas File Valid',
                          style: raFont(10.5, FontWeight.w700, const Color(0xFF356A3D))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: DesignTokens.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDDE3EC)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('BCA mobile • m-Transfer',
                                style: raFont(12, FontWeight.w700, const Color(0xFF00529C))),
                            Text('BERHASIL',
                                style: raFont(10.5, FontWeight.w700, const Color(0xFF356A3D))),
                          ],
                        ),
                        const Divider(height: 16),
                        _receiptRow('WAKTU', '24/01/2025 14:28:05'),
                        _receiptRow('KE REKENING', '882019211'),
                        _receiptRow('PENERIMA', 'YAYASAN BAHARI LESTARI INDONESIA'),
                        _receiptRow('JUMLAH', 'Rp 250.000,00'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Catatan / Alasan Penolakan (Wajib jika Ditolak)',
                      style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _noteCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Tuliskan keterangan detail untuk donatur jika transaksi ditolak...',
                      hintStyle: raFont(11, FontWeight.w400, DesignTokens.textSecondary),
                      filled: true,
                      fillColor: DesignTokens.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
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

  Widget _receiptRow(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
          Text(v, style: raFont(11, FontWeight.w700, DesignTokens.textPrimary)),
        ],
      ),
    );
  }
}
