/// <code-connect file="Figma" node-id="2601-1513" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../services/local_db_service.dart';
import '../widgets/ruang_aksi_components.dart';

class DonasiBarangLayakPakaiScreen extends StatefulWidget {
  const DonasiBarangLayakPakaiScreen({super.key});

  @override
  State<DonasiBarangLayakPakaiScreen> createState() =>
      _DonasiBarangLayakPakaiScreenState();
}

class _DonasiBarangLayakPakaiScreenState
    extends State<DonasiBarangLayakPakaiScreen> {
  int _berasQty = 0;
  int _minyakQty = 0;
  bool _pakaianSelected = false;
  final List<Map<String, dynamic>> _customItems = [];
  final _noteCtrl = TextEditingController();
  final List<PickedPhoto> _photos = [];

  @override
  void initState() {
    super.initState();
    _restoreGoodsDraft();
  }

  Future<void> _restoreGoodsDraft() async {
    final saved = await LocalDbService.getDraft('goods_donation');
    final source = saved ?? (DemoSession.donationDraft.isNotEmpty ? DemoSession.donationDraft : null);
    if (source == null || !mounted) return;
    setState(() {
      _berasQty = ((source['berasQty'] ?? 0) as num).toInt();
      _minyakQty = ((source['minyakQty'] ?? 0) as num).toInt();
      _pakaianSelected = source['pakaianSelected'] == true;
      if (source['customItems'] is List) {
        _customItems
          ..clear()
          ..addAll((source['customItems'] as List)
              .map((e) => Map<String, dynamic>.from(e as Map)));
      }
      if ((source['note'] ?? '').toString().isNotEmpty) {
        _noteCtrl.text = source['note'].toString();
      }
    });
  }

  int get _totalCustomQty =>
      _customItems.fold<int>(0, (sum, item) => sum + (item['qty'] as int));

  int get _totalKinds =>
      (_berasQty > 0 ? 1 : 0) +
      (_minyakQty > 0 ? 1 : 0) +
      (_pakaianSelected ? 1 : 0) +
      _customItems.length;

  int get _totalItems =>
      _berasQty + _minyakQty + (_pakaianSelected ? 1 : 0) + _totalCustomQty;

  List<Map<String, dynamic>> _buildSelectedItemsList() {
    return [
      if (_berasQty > 0) {'name': 'Beras / Bahan Pokok', 'qty': _berasQty, 'unit': 'Karung'},
      if (_minyakQty > 0) {'name': 'Minyak Goreng / Pangan', 'qty': _minyakQty, 'unit': 'Unit'},
      if (_pakaianSelected) {'name': 'Pakaian Layak Pakai', 'qty': 1, 'unit': 'Paket'},
      ..._customItems.map((e) => {'name': e['name'], 'qty': e['qty'], 'unit': 'Unit'}),
    ];
  }

  String _buildSummary() {
    return _buildSelectedItemsList()
        .map((e) => '${e['name']} ${e['qty']} ${e['unit']}')
        .join(', ');
  }

  void _saveDraftToSession() {
    DemoSession.donationDraft['items'] = _buildSelectedItemsList();
    DemoSession.donationDraft['itemsSummary'] = _buildSummary();
    DemoSession.donationDraft['totalKinds'] = _totalKinds;
    DemoSession.donationDraft['totalItems'] = _totalItems;
    DemoSession.donationDraft['note'] = _noteCtrl.text.trim();
    DemoSession.donationDraft['berasQty'] = _berasQty;
    DemoSession.donationDraft['minyakQty'] = _minyakQty;
    DemoSession.donationDraft['pakaianSelected'] = _pakaianSelected;
    DemoSession.donationDraft['customItems'] = List<Map<String, dynamic>>.from(_customItems);
    LocalDbService.saveDraft('goods_donation', {
      'berasQty': _berasQty,
      'minyakQty': _minyakQty,
      'pakaianSelected': _pakaianSelected,
      'customItems': _customItems,
      'note': _noteCtrl.text.trim(),
    });
  }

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
              decoration: const InputDecoration(labelText: 'Jumlah'),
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
    final c = DemoSession.activeCampaign;
    final organizer = (c?['organizer'] ?? c?['nama_komunitas'] ?? 'Posko Komunitas').toString();
    final location = (c?['location'] ?? c?['lokasi_kegiatan'] ?? 'Sesuai alamat komunitas').toString();

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Donasi Barang'),
      bottomNavigationBar: StickyBottomBar(
        topLabel: 'Total Item',
        valueLabel: '$_totalKinds Jenis • $_totalItems Item',
        buttonText: 'Kirim Donasi Barang',
        onPressed: () async {
          if (!FormValidator.validate(context, [
            _totalItems <= 0 ? 'Pilih minimal 1 item barang donasi' : null,
            _photos.isEmpty
                ? 'Unggah minimal 1 foto kondisi barang terlebih dahulu'
                : null,
          ])) {
            return;
          }
          _saveDraftToSession();
          final proofUrl = _photos.isNotEmpty
              ? await BackendService.uploadFileBytes(
                  bucket: 'goods-photos',
                  fileName: _photos.first.name,
                  bytes: _photos.first.bytes,
                )
              : null;
          final res = await BackendService.submitDonation(
            donationType: 'goods',
            deliveryMethod: 'Drop-off Langsung',
            itemsSummary: _buildSummary(),
            proofUrl: proofUrl,
            note: _noteCtrl.text.trim(),
          );
          await LocalDbService.clearDraft('goods_donation');
          DemoSession.donationDraft.clear();
          if (context.mounted) {
            Navigator.of(context).pushNamed('/konfirmasi-donasi-barang', arguments: res);
          }
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CampaignMiniCard(badgeText: 'Donasi Barang'),
            const SizedBox(height: 14),
            _buildGoodsSelectionCard(),
            const SizedBox(height: 14),
            _buildPhotoValidationCard(),
            const SizedBox(height: 14),
            _buildDeliveryMethodsCard(context, organizer, location),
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
              Text('$_totalKinds Terpilih',
                  style: raFont(11, FontWeight.w600, const Color(0xFF356A3D))),
            ],
          ),
          const SizedBox(height: 12),
          _qtyItem(
            title: 'Beras / Bahan Pokok',
            subtitle: 'Kemasan utuh & layak konsumsi',
            qty: _berasQty,
            unit: 'Karung',
            onMinus: () => setState(() => _berasQty = _berasQty > 0 ? _berasQty - 1 : 0),
            onPlus: () => setState(() => _berasQty++),
          ),
          const SizedBox(height: 10),
          _qtyItem(
            title: 'Minyak Goreng / Pangan Kemasan',
            subtitle: 'Kemasan tersegel & tidak kedaluwarsa',
            qty: _minyakQty,
            unit: 'Unit',
            onMinus: () => setState(() => _minyakQty = _minyakQty > 0 ? _minyakQty - 1 : 0),
            onPlus: () => setState(() => _minyakQty++),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => setState(() => _pakaianSelected = !_pakaianSelected),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _pakaianSelected ? const Color(0xFFF6FBF8) : DesignTokens.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _pakaianSelected ? const Color(0xFF356A3D) : Colors.transparent,
                ),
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
                        Text('Bersih, rapi, dan siap dipakai',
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
    required String title,
    required String subtitle,
    required int qty,
    required String unit,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    final active = qty > 0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFF6FBF8) : DesignTokens.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active ? const Color(0xFF356A3D) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                active ? Icons.check_box : Icons.check_box_outline_blank,
                color: active ? const Color(0xFF356A3D) : DesignTokens.textSecondary,
                size: 20,
              ),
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

  Widget _buildDeliveryMethodsCard(BuildContext context, String organizer, String location) {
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
                Text('Posko $organizer',
                    style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                Text(location,
                    style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _otherMethod(
            'Kurir Mandiri',
            'Kirim via ekspedisi (JNE, J&T, Gosend, dll)',
            () {
              _saveDraftToSession();
              Navigator.of(context).pushReplacementNamed('/donasi-barang-kurir-mandiri');
            },
          ),
          const SizedBox(height: 8),
          _otherMethod(
            'Community Pick-up',
            'Dijemput oleh armada relawan komunitas',
            () {
              _saveDraftToSession();
              Navigator.of(context).pushReplacementNamed('/donasi-barang-comunity-pick-up');
            },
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
