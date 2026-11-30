/// <code-connect file="Figma" node-id="2601-7763" />
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/backend_service.dart';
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

  String _formatRp(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  Uint8List? _decodeProof(String? url) {
    if (url == null || !url.startsWith('data:image/')) return null;
    final comma = url.indexOf(',');
    if (comma < 0) return null;
    try {
      return base64Decode(url.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> item = args is Map<String, dynamic>
        ? args
        : (DemoSession.activeModerationItem ?? {});

    final trxId = (item['id'] ?? item['donation_id'] ?? DemoSession.activeModerationId ?? '').toString();
    final actionId = (item['action_id'] ?? '').toString();
    final donor = (item['donor'] ?? 'Donatur').toString();
    final time = (item['time'] ?? '-').toString();
    final program = (item['program'] ?? item['judul_kampanye'] ?? 'Kampanye Donasi').toString();
    final organizer = (item['organizer'] ?? '-').toString();
    final method =
        (item['method'] ?? item['metode_penyerahan_barang'] ?? 'Transfer Manual').toString();
    final nominal = ((item['nominal'] ?? (item['amount'] is num ? item['amount'] : 0)) as num).toInt();
    final proofBytes = _decodeProof(item['bukti_url']?.toString());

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
                    if (trxId.isNotEmpty) {
                      await BackendService.updateStatus(
                        'donations',
                        trxId,
                        'rejected',
                        note: _noteCtrl.text.trim(),
                      );
                    }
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
                    if (trxId.isNotEmpty) {
                      await BackendService.updateStatus(
                        'donations',
                        trxId,
                        'verified',
                        actionId: actionId,
                        donationAmount: nominal,
                      );
                    }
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
                Text('ID: ${trxId.isEmpty ? '-' : trxId}',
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
                'Progres kampanye & riwayat donatur diperbarui otomatis setelah bukti terkonfirmasi valid.',
                style: raFont(11.5, FontWeight.w500, Colors.white),
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(donor,
                      style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                  Text(time,
                      style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
                  const Divider(height: 18),
                  Text(program,
                      style: raFont(12.5, FontWeight.w700, const Color(0xFF356A3D))),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        nominal > 0
                            ? _formatRp(nominal)
                            : (item['amount'] ?? '-').toString(),
                        style: raFont(18, FontWeight.w700, const Color(0xFF356A3D)),
                      ),
                      Text(method,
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
                  Text('Pratinjau Bukti Pembayaran',
                      style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 10),
                  if (proofBytes != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(proofBytes, fit: BoxFit.contain),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: DesignTokens.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFDDE3EC)),
                      ),
                      child: Column(
                        children: [
                          _receiptRow('WAKTU', time),
                          _receiptRow('PENERIMA', organizer),
                          _receiptRow('JUMLAH', nominal > 0 ? _formatRp(nominal) : '-'),
                          _receiptRow('LAMPIRAN', (item['bukti_url'] ?? 'Tidak ada').toString()),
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
          Flexible(
            child: Text(v,
                textAlign: TextAlign.right,
                style: raFont(11, FontWeight.w700, DesignTokens.textPrimary)),
          ),
        ],
      ),
    );
  }
}
