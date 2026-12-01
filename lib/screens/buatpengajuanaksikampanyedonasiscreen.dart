/// <code-connect file="Figma" node-id="2601-5386" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/local_db_service.dart';
import '../widgets/ruang_aksi_components.dart';

class BuatPengajuanAksiKampanyeDonasiScreen extends StatefulWidget {
  const BuatPengajuanAksiKampanyeDonasiScreen({super.key});

  @override
  State<BuatPengajuanAksiKampanyeDonasiScreen> createState() =>
      _BuatPengajuanAksiKampanyeDonasiScreenState();
}

class _BuatPengajuanAksiKampanyeDonasiScreenState
    extends State<BuatPengajuanAksiKampanyeDonasiScreen> {
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  int _donationType = 2; // 0: Dana, 1: Barang, 2: Keduanya
  final Set<String> _selectedSdgs = {'SDG 1'};

  final _sdgOptions = const [
    'SDG 1: Tanpa Kemiskinan',
    'SDG 12: Konsumsi Bertanggung Jawab',
    'SDG 17: Kemitraan',
  ];

  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final draft = await LocalDbService.getDraft('campaign_draft');
    if (draft == null || !mounted) return;
    setState(() {
      _titleCtrl.text = (draft['title'] ?? '').toString();
      _locationCtrl.text = (draft['location'] ?? '').toString();
      _targetCtrl.text = (draft['target'] ?? '').toString();
      _descCtrl.text = (draft['desc'] ?? '').toString();
      if (draft['sdgs'] is List) {
        _selectedSdgs
          ..clear()
          ..addAll((draft['sdgs'] as List).map((e) => e.toString()));
      }
    });
  }

  Future<void> _saveDraft() async {
    final existing = await LocalDbService.getDraft('campaign_draft') ?? {};
    await LocalDbService.saveDraft('campaign_draft', {
      ...existing,
      'title': _titleCtrl.text.trim(),
      'location': _locationCtrl.text.trim(),
      'target': _targetCtrl.text.trim(),
      'desc': _descCtrl.text.trim(),
      'sdgs': _selectedSdgs.toList(),
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _targetCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !_submitted) _saveDraft();
      },
      child: Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Buat Pengajuan'),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFECEFF3))),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: () async {
                if (!FormValidator.validate(context, [
                  FormValidator.requiredText(_titleCtrl.text, 'Judul kampanye', minLength: 8),
                  FormValidator.requiredText(_locationCtrl.text, 'Lokasi penyaluran', minLength: 5),
                  _selectedSdgs.isEmpty ? 'Pilih minimal 1 kategori SDG' : null,
                  FormValidator.amountMin(_targetCtrl.text, 100000, 'Target dana'),
                  FormValidator.requiredText(_descCtrl.text, 'Deskripsi kampanye', minLength: 20),
                ])) {
                  return;
                }
                final targetAmount = int.tryParse(
                        _targetCtrl.text.replaceAll(RegExp(r'\D'), '')) ??
                    0;
                await BackendService.submitCampaign(
                  type: 'donation',
                  title: _titleCtrl.text.trim(),
                  description: _descCtrl.text.trim(),
                  targetAmount: targetAmount,
                  location: _locationCtrl.text.trim(),
                  sdgTags: _selectedSdgs.toList(),
                );
                _submitted = true;
                await LocalDbService.clearDraft('campaign_draft');
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pengajuan kampanye berhasil dikirim untuk kurasi!')),
                );
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('Ajukan Kampanye Sekarang ✈',
                  style: raFont(13.5, FontWeight.w700, Colors.white)),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTypeSwitcher(context),
            const SizedBox(height: 14),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Informasi Dasar',
                      style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 10),
                  _field('Judul Kampanye Donasi *', _titleCtrl),
                  const SizedBox(height: 10),
                  _field('Lokasi Posko / Penyaluran *', _locationCtrl),
                  const SizedBox(height: 10),
                  Text('Kategori SDG Terkait *',
                      style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _sdgOptions.map((label) {
                      final key = label.split(':').first.trim();
                      final active = _selectedSdgs.contains(key);
                      return GestureDetector(
                        onTap: () => setState(() {
                          active ? _selectedSdgs.remove(key) : _selectedSdgs.add(key);
                        }),
                        child: _chip(label, active),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Detail Donasi',
                      style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _typeBtn(0, 'Dana'),
                      const SizedBox(width: 6),
                      _typeBtn(1, 'Barang'),
                      const SizedBox(width: 6),
                      _typeBtn(2, 'Keduanya'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _field('Target Penggalangan Dana (Rp) *', _targetCtrl),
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
                      Text('Cerita & Deskripsi Kampanye',
                          style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final result = await Navigator.of(context).pushNamed(
                              '/buat-pengajuan-aksi-modal-asistensi-gemini-ai');
                          if (result is String && result.trim().isNotEmpty && mounted) {
                            setState(() => _descCtrl.text = result.trim());
                          }
                        },
                        icon: const Icon(Icons.auto_awesome,
                            size: 14, color: Color(0xFFB45309)),
                        label: Text('Bantu Tulis dengan AI',
                            style: raFont(10.5, FontWeight.w700, const Color(0xFFB45309))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _field('Deskripsi Lengkap *', _descCtrl, maxLines: 4),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildTypeSwitcher(BuildContext context) {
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.center,
              child: Text('Kampanye Donasi',
                  style: raFont(12, FontWeight.w700, const Color(0xFF356A3D))),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () async {
                await _saveDraft();
                if (context.mounted) {
                  Navigator.of(context).pushReplacementNamed(
                      '/buat-pengajuan-aksi-kegiatan-volunteer');
                }
              },
              child: Container(
                height: 40,
                alignment: Alignment.center,
                child: Text('Kegiatan Volunteer',
                    style: raFont(12, FontWeight.w600, DesignTokens.textSecondary)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeBtn(int idx, String label) {
    final active = _donationType == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _donationType = idx),
        child: Container(
          height: 38,
          decoration: BoxDecoration(
            color: active ? const Color(0xFFECFDF3) : DesignTokens.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: active ? const Color(0xFF356A3D) : const Color(0xFFE2E8F0)),
          ),
          alignment: Alignment.center,
          child: Text(label,
              style: raFont(12, FontWeight.w700,
                  active ? const Color(0xFF356A3D) : DesignTokens.textSecondary)),
        ),
      ),
    );
  }

  Widget _chip(String label, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF356A3D) : DesignTokens.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: raFont(11, FontWeight.w600,
              active ? Colors.white : DesignTokens.textPrimary)),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: raFont(11.5, FontWeight.w700, DesignTokens.textPrimary)),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          style: raFont(12, FontWeight.w500, DesignTokens.textPrimary),
          decoration: InputDecoration(
            filled: true,
            fillColor: DesignTokens.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }
}
