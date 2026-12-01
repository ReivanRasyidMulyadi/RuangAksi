/// <code-connect file="Figma" node-id="2601-1974" />
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../widgets/ruang_aksi_components.dart';

class DonasiDanaNominalPembayaranScreen extends StatefulWidget {
  const DonasiDanaNominalPembayaranScreen({super.key});

  @override
  State<DonasiDanaNominalPembayaranScreen> createState() =>
      _DonasiDanaNominalPembayaranScreenState();
}

class _DonasiDanaNominalPembayaranScreenState
    extends State<DonasiDanaNominalPembayaranScreen> {
  int _selectedNominal = 50000;
  final _customNominalCtrl = TextEditingController();
  bool _hambaAllah = false;
  bool _hasProof = false;
  String _proofName = '';
  Uint8List? _proofBytes;

  Future<void> _pickProofImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 900,
      imageQuality: 75,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _hasProof = true;
      _proofName = file.name;
      _proofBytes = bytes;
    });
  }

  final _nominals = const [10000, 25000, 50000, 100000];

  @override
  void dispose() {
    _customNominalCtrl.dispose();
    super.dispose();
  }

  String _formatRp(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Donasi Dana Nominal & Pembayaran'),
      bottomNavigationBar: StickyBottomBar(
        topLabel: 'Total Donasi',
        valueLabel: _formatRp(_selectedNominal),
        buttonText: 'Kirim Donasi',
        onPressed: () async {
          if (!FormValidator.validate(context, [
            _selectedNominal < 10000
                ? 'Nominal donasi minimal Rp 10.000'
                : null,
            !_hasProof ? 'Unggah bukti transfer terlebih dahulu' : null,
          ])) {
            return;
          }
          String? proofPath;
          if (_proofBytes != null) {
            proofPath = await BackendService.uploadFileBytes(
              bucket: 'payment-proofs',
              fileName: _proofName,
              bytes: _proofBytes!,
            );
          }
          await BackendService.submitDonation(
            donationType: 'money',
            amount: _selectedNominal,
            proofUrl: proofPath ?? _proofName,
            isAnonymous: _hambaAllah,
          );
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Donasi dana berhasil dikirim!')),
          );
          Navigator.of(context).pushReplacementNamed('/aksi-saya-tab-donasi');
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CampaignMiniCard(badgeText: 'Dukungan Dana'),
            const SizedBox(height: 14),
            _buildNominalCard(),
            const SizedBox(height: 14),
            _buildBankTransferCard(),
            const SizedBox(height: 14),
            _buildProofCard(),
            const SizedBox(height: 14),
            _buildAnonymousToggle(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.verified_user_outlined,
                    size: 13, color: Color(0xFF356A3D)),
                const SizedBox(width: 5),
                Text('100% donasi disalurkan ke kampanye tanpa potongan tersembunyi',
                    style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNominalCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Pilih Nominal Donasi',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              Text('Paling Cepat',
                  style: raFont(11, FontWeight.w600, const Color(0xFF356A3D))),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 3.1,
            children: _nominals.map((n) {
              final selected = _selectedNominal == n;
              return GestureDetector(
                onTap: () => setState(() {
                  _selectedNominal = n;
                  _customNominalCtrl.clear();
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFF356A3D) : DesignTokens.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected ? const Color(0xFF356A3D) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatRp(n),
                        style: raFont(13, FontWeight.w700,
                            selected ? Colors.white : DesignTokens.textPrimary),
                      ),
                      if (selected)
                        const Icon(Icons.check_circle, size: 16, color: Colors.white),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _customNominalCtrl,
            keyboardType: TextInputType.number,
            onChanged: (v) {
              final parsed = int.tryParse(v.replaceAll(RegExp(r'[^0-9]'), ''));
              if (parsed != null && parsed >= 10000) {
                setState(() => _selectedNominal = parsed);
              }
            },
            decoration: InputDecoration(
              prefixText: 'Rp  ',
              hintText: 'Ketik nominal lain...',
              hintStyle: raFont(13, FontWeight.w400, DesignTokens.textSecondary),
              filled: true,
              fillColor: DesignTokens.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          const SizedBox(height: 6),
          Text('Minimal donasi Rp 10.000',
              style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildBankTransferCard() {
    final c = DemoSession.activeCampaign;
    final organizer = (c?['organizer'] ?? c?['nama_komunitas'] ?? 'Penyelenggara Kampanye').toString();
    final bankInfo = (c?['bank_info'] ?? '').toString().trim();

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Transfer ke Rekening Resmi',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              Text('Verifikasi Kurator',
                  style: raFont(10.5, FontWeight.w600, const Color(0xFF356A3D))),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bankInfo.isNotEmpty
                      ? bankInfo
                      : 'Rekening resmi milik penyelenggara akan tampil sesuai berkas komunitas terverifikasi.',
                  style: raFont(13, FontWeight.w700, DesignTokens.textPrimary),
                ),
                const SizedBox(height: 8),
                if (bankInfo.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: bankInfo));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Info rekening disalin')),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 14),
                    label: Text('Salin Rekening',
                        style: raFont(11, FontWeight.w600, const Color(0xFF356A3D))),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF356A3D),
                      side: const BorderSide(color: Color(0xFF356A3D)),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    ),
                  ),
                const SizedBox(height: 6),
                Text('a.n. $organizer',
                    style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: Color(0xFFB45309)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Harap simpan dan unggah bukti transfer untuk verifikasi oleh kurator RuangAksi.',
                    style: raFont(11, FontWeight.w500, const Color(0xFF92400E)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProofCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Bukti Pembayaran',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              Text('Terunggah',
                  style: raFont(11, FontWeight.w600, const Color(0xFF356A3D))),
            ],
          ),
          const SizedBox(height: 10),
          if (_hasProof)
            InkWell(
              onTap: _pickProofImage,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFB7E4C7)),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _proofBytes != null
                          ? Image.memory(_proofBytes!,
                              width: 44, height: 44, fit: BoxFit.cover)
                          : Container(
                              width: 44,
                              height: 44,
                              color: const Color(0xFF356A3D),
                              child: const Icon(Icons.receipt_long,
                                  color: Colors.white, size: 20),
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_proofName,
                              style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                          Text(
                              _proofBytes != null
                                  ? 'Foto dipilih • Ketuk untuk ganti'
                                  : 'Ketuk di sini untuk unggah foto asli',
                              style: raFont(10.5, FontWeight.w500, const Color(0xFF356A3D))),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() {
                        _hasProof = false;
                        _proofBytes = null;
                      }),
                      icon: const Icon(Icons.delete_outline,
                          color: DesignTokens.error, size: 20),
                    ),
                  ],
                ),
              ),
            )
          else
            OutlinedButton.icon(
              onPressed: _pickProofImage,
              icon: const Icon(Icons.upload_file),
              label: const Text('Unggah Bukti Transfer'),
            ),
        ],
      ),
    );
  }

  Widget _buildAnonymousToggle() {
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Donasi sebagai Hamba Allah',
                    style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                Text('Nama Anda tidak akan ditampilkan di daftar donatur.',
                    style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
              ],
            ),
          ),
          Switch(
            value: _hambaAllah,
            activeColor: const Color(0xFF356A3D),
            onChanged: (v) => setState(() => _hambaAllah = v),
          ),
        ],
      ),
    );
  }
}
