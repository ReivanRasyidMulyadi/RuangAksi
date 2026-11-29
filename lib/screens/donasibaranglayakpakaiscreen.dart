/// <code-connect file="Figma" node-id="2601-1513" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/supabase_service.dart';
import '../widgets/ruang_aksi_components.dart';

class DonasiBarangLayakPakaiScreen extends StatefulWidget {
  const DonasiBarangLayakPakaiScreen({super.key});

  @override
  State<DonasiBarangLayakPakaiScreen> createState() =>
      _DonasiBarangLayakPakaiScreenState();
}

class _DonasiBarangLayakPakaiScreenState
    extends State<DonasiBarangLayakPakaiScreen> {
  int _berasQty = 4;
  int _minyakQty = 6;
  bool _pakaianSelected = false;
  final List<Map<String, dynamic>> _customItems = [];
  final _noteCtrl = TextEditingController();
  final List<PickedPhoto> _photos = [];

  int get _totalCustomQty =>
      _customItems.fold<int>(0, (sum, item) => sum + (item['qty'] as int));

  int get _totalKinds =>
      2 + (_pakaianSelected ? 1 : 0) + _customItems.length;

  Future<void> _showAddCustomItemDialog() async {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Tambah Jenis Barang',
            style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Barang',
                hintText: 'Contoh: Selimut / Susu Bayi',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final qty = int.tryParse(qtyCtrl.text.trim()) ?? 1;
              if (name.isNotEmpty) {
                Navigator.of(ctx).pop({'name': name, 'qty': qty > 0 ? qty : 1});
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF356A3D),
              foregroundColor: Colors.white,
            ),
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
    if (result != null && mounted) {
      setState(() => _customItems.add(result));
    }
  }

  Future<void> _addPhoto() async {
    final picked = await pickPhotoFromGallery();
    if (picked != null && mounted) {
      setState(() => _photos.add(picked));
    }
  }

  @override
  void dispose() {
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
        valueLabel: '$_totalKinds Jenis Barang • ${_berasQty + _minyakQty + _totalCustomQty} Item',
        buttonText: 'Kirim Donasi Barang',
        onPressed: () async {
          if (!FormValidator.validate(context, [
            (_berasQty + _minyakQty + _totalCustomQty) <= 0
                ? 'Pilih minimal 1 item barang donasi'
                : null,
            _photos.isEmpty
                ? 'Unggah minimal 1 foto kondisi barang terlebih dahulu'
                : null,
          ])) {
            return;
          }
          final customSummary = _customItems
              .map((e) => '${e['name']} ${e['qty']} Unit')
              .join(', ');
          final fullSummary = [
            'Beras $_berasQty Karung',
            'Minyak $_minyakQty Botol',
            if (_pakaianSelected) 'Pakaian Layak Pakai',
            if (customSummary.isNotEmpty) customSummary,
          ].join(', ');
          await SupabaseService.submitDonation(
            donationType: 'goods',
            deliveryMethod: 'Drop-off Langsung',
            itemsSummary: fullSummary,
          );
          if (context.mounted) {
            Navigator.of(context).pushNamed('/konfirmasi-donasi-barang');
          }
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CampaignMiniCard(),
            const SizedBox(height: 14),
            _buildGoodsSelectionCard(),
            const SizedBox(height: 14),
            _buildPhotoValidationCard(),
            const SizedBox(height: 14),
            _buildDeliveryMethodsCard(context),
            const SizedBox(height: 14),
            _buildNotesCard(),
            const SizedBox(height: 14),
            _buildTransparencyBanner(),
          ],
        ),
      ),
    );
  }

  Widget _buildGoodsSelectionCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Pilih Barang yang Didonasikan',
                  style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
              Text('2 Terpilih',
                  style: raFont(11, FontWeight.w600, const Color(0xFF356A3D))),
            ],
          ),
          const SizedBox(height: 12),
          _qtyItem(
            selected: true,
            title: 'Beras Premium / Karung 5kg',
            subtitle: 'Dibutuhkan 80 kg • 5 Karung',
            qty: _berasQty,
            unit: 'Karung',
            onMinus: () => setState(() => _berasQty = (_berasQty > 1 ? _berasQty - 1 : 1)),
            onPlus: () => setState(() => _berasQty++),
          ),
          const SizedBox(height: 10),
          _qtyItem(
            selected: true,
            title: 'Minyak Goreng Kemasan 1L',
            subtitle: 'Dibutuhkan 65 Liter',
            qty: _minyakQty,
            unit: 'Botol/Pouch',
            onMinus: () => setState(() => _minyakQty = (_minyakQty > 1 ? _minyakQty - 1 : 1)),
            onPlus: () => setState(() => _minyakQty++),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => setState(() => _pakaianSelected = !_pakaianSelected),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: DesignTokens.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    _pakaianSelected ? Icons.check_box : Icons.check_box_outline_blank,
                    color: _pakaianSelected ? const Color(0xFF356A3D) : DesignTokens.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pakaian Layak Pakai (Dewasa/Anak)',
                            style: raFont(12.5, FontWeight.w600, DesignTokens.textPrimary)),
                        Text('Dibutuhkan 50 Paket',
                            style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          ..._customItems.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;
            final qty = item['qty'] as int;
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: _qtyItem(
                selected: true,
                title: item['name'] as String,
                subtitle: 'Barang Tambahan',
                qty: qty,
                unit: 'Unit',
                onMinus: () => setState(() {
                  if (qty > 1) {
                    _customItems[idx]['qty'] = qty - 1;
                  } else {
                    _customItems.removeAt(idx);
                  }
                }),
                onPlus: () => setState(() => _customItems[idx]['qty'] = qty + 1),
              ),
            );
          }),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showAddCustomItemDialog,
              icon: const Icon(Icons.add, size: 16),
              label: Text('Tambah Jenis Barang Lainnya',
                  style: raFont(12, FontWeight.w600, const Color(0xFF356A3D))),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF356A3D),
                side: const BorderSide(color: Color(0xFFC7E2D2)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyItem({
    required bool selected,
    required String title,
    required String subtitle,
    required int qty,
    required String unit,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6FBF8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF356A3D)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.check_box, color: Color(0xFF356A3D), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
                    Text(subtitle, style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Jumlah Unit', style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
              Row(
                children: [
                  _stepBtn(Icons.remove, onMinus, false),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: [
                        Text('$qty', style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                        Text(unit, style: raFont(9.5, FontWeight.w500, DesignTokens.textSecondary)),
                      ],
                    ),
                  ),
                  _stepBtn(Icons.add, onPlus, true),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback onTap, bool primary) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: primary ? const Color(0xFF356A3D) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: primary ? null : Border.all(color: const Color(0xFFDDE3EC)),
        ),
        child: Icon(icon, size: 16, color: primary ? Colors.white : DesignTokens.textPrimary),
      ),
    );
  }

  Widget _buildPhotoValidationCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Foto Kondisi Barang',
                  style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
              Text('${_photos.length}/3 Terupload',
                  style: raFont(11, FontWeight.w600, const Color(0xFF356A3D))),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (_photos.isNotEmpty)
                ..._photos.take(2).map((p) => Expanded(
                      child: Container(
                        height: 68,
                        margin: const EdgeInsets.only(right: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.memory(p.bytes, fit: BoxFit.cover),
                        ),
                      ),
                    ))
              else ...[
                _photoBox(Icons.inventory_2_rounded),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: InkWell(
                  onTap: _addPhoto,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 68,
                    decoration: BoxDecoration(
                      color: DesignTokens.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_a_photo_outlined,
                            size: 18, color: DesignTokens.textSecondary),
                        const SizedBox(height: 3),
                        Text('Tambah Foto',
                            style: raFont(10, FontWeight.w600, DesignTokens.textSecondary)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _photoBox(IconData icon) {
    return Expanded(
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: const Color(0xFFE6F2EC),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 28, color: const Color(0xFF356A3D)),
      ),
    );
  }

  Widget _buildDeliveryMethodsCard(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pilih Metode Penyerahan',
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 10),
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
                    Text('Drop-off Langsung',
                        style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF3),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text('Rekomendasi',
                          style: raFont(10, FontWeight.w700, const Color(0xFF356A3D))),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Posko Siaga Lentera Asa',
                    style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                Text('Balai Warga RW 04, Muara Gembong, Bekasi • Buka setiap hari 08:00 - 18:00 WIB',
                    style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _otherMethod(
            'Kurir Mandiri',
            'Kirim via ekspedisi (JNE, J&T, Gosend, dll)',
            () => Navigator.of(context).pushReplacementNamed('/donasi-barang-kurir-mandiri'),
          ),
          const SizedBox(height: 8),
          _otherMethod(
            'Community Pick-up',
            'Dijemput oleh armada relawan komunitas',
            () => Navigator.of(context).pushReplacementNamed('/donasi-barang-comunity-pick-up'),
          ),
        ],
      ),
    );
  }

  Widget _otherMethod(String title, String sub, VoidCallback onTap) {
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
            const Icon(Icons.chevron_right, size: 18, color: DesignTokens.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Catatan untuk Koordinator Logistik',
              style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 8),
          TextField(
            controller: _noteCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Tulis catatan khusus mengenai kondisi barang atau estimasi kedatangan...',
              hintStyle: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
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
    );
  }

  Widget _buildTransparencyBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_user, size: 18, color: Color(0xFF356A3D)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Transparansi Penyaluran 100% Terverifikasi — Setiap barang yang Anda donasikan akan dicatat di buku logistik komunitas.',
              style: raFont(11, FontWeight.w500, const Color(0xFF1E4632)),
            ),
          ),
        ],
      ),
    );
  }
}
