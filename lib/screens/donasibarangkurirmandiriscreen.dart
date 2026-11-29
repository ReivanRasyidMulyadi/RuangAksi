/// <code-connect file="Figma" node-id="2601-1255" />
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class DonasiBarangKurirMandiriScreen extends StatefulWidget {
  const DonasiBarangKurirMandiriScreen({super.key});

  @override
  State<DonasiBarangKurirMandiriScreen> createState() =>
      _DonasiBarangKurirMandiriScreenState();
}

class _DonasiBarangKurirMandiriScreenState
    extends State<DonasiBarangKurirMandiriScreen> {
  String _selectedCourier = 'J&T Express';
  final _resiCtrl = TextEditingController(text: 'JT8123481239');
  final _noteCtrl = TextEditingController(
      text: 'Kemasan sudah dibungkus bubble wrap dan plastik tahan air agar aman saat ekspedisi.');
  bool _confirmed = true;

  @override
  void dispose() {
    _resiCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Donasi Barang'),
      bottomNavigationBar: StickyBottomBar(
        topLabel: 'Total Item',
        valueLabel: '2 Jenis • 10 Item',
        buttonText: 'Kirim Donasi Barang',
        onPressed: () {
          if (!FormValidator.validate(context, [
            FormValidator.requiredText(_selectedCourier, 'Nama kurir'),
            FormValidator.requiredText(_resiCtrl.text, 'Nomor resi', minLength: 6),
            !_confirmed ? 'Centang konfirmasi pengiriman kurir terlebih dahulu' : null,
          ])) {
            return;
          }
          Navigator.of(context).pushNamed('/konfirmasi-donasi-barang');
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CampaignMiniCard(),
            const SizedBox(height: 12),
            const LogisticsSummaryCard(),
            const SizedBox(height: 12),
            _buildMethodSection(context),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Catatan untuk Tim Posko Logistik',
                      style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _noteCtrl,
                    maxLines: 2,
                    style: raFont(12, FontWeight.w400, DesignTokens.textPrimary),
                    decoration: InputDecoration(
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

  Widget _buildMethodSection(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pilih Metode Penyerahan',
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 10),
          _switchOption(
            'Drop-off Langsung',
            'Antar langsung ke posko terdekat',
            () => Navigator.of(context).pushReplacementNamed('/donasi-barang-layak-pakai'),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF6FBF8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF356A3D), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.radio_button_checked,
                        size: 18, color: Color(0xFF356A3D)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('Via Kurir Mandiri (Kirim via Ekspedisi)',
                          style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ALAMAT TUJUAN PENGIRIMAN',
                          style: raFont(10, FontWeight.w700, const Color(0xFF356A3D))),
                      const SizedBox(height: 4),
                      Text('Posko Siaga Lentera Asa',
                          style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                      Text(
                        'Balai Warga RW 04, Desa Pantai Bahagia, Kec. Muara Gembong, Kab. Bekasi 17730 • 0812-3456-7890',
                        style: raFont(11, FontWeight.w400, DesignTokens.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Clipboard.setData(const ClipboardData(
                                text: 'Posko Siaga Lentera Asa, Balai Warga RW 04, Muara Gembong, Bekasi 17730'));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Alamat tujuan disalin')),
                            );
                          },
                          icon: const Icon(Icons.copy, size: 14),
                          label: Text('Salin Alamat Lengkap',
                              style: raFont(11.5, FontWeight.w600, const Color(0xFF356A3D))),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF356A3D),
                            side: const BorderSide(color: Color(0xFFC7E2D2)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text('Pilih Jasa Ekspedisi',
                    style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedCourier,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFDDE3EC)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  items: const ['J&T Express', 'JNE Reguler', 'SiCepat', 'GoSend / Grab']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedCourier = v);
                  },
                ),
                const SizedBox(height: 10),
                Text('Nomor Resi Pengiriman',
                    style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _resiCtrl,
                  decoration: InputDecoration(
                    hintText: 'Contoh: JT8123481239',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFDDE3EC)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  value: _confirmed,
                  onChanged: (v) => setState(() => _confirmed = v ?? false),
                  contentPadding: EdgeInsets.zero,
                  activeColor: const Color(0xFF356A3D),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    'Saya menyatakan barang layak pakai & dikemas aman.',
                    style: raFont(11, FontWeight.w500, DesignTokens.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _switchOption(
            'Community Pick-up',
            'Dijemput oleh armada relawan komunitas',
            () => Navigator.of(context).pushReplacementNamed('/donasi-barang-comunity-pick-up'),
          ),
        ],
      ),
    );
  }

  Widget _switchOption(String title, String sub, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: DesignTokens.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.radio_button_off, size: 18, color: DesignTokens.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
                  Text(sub, style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
