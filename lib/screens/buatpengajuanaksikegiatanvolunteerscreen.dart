/// <code-connect file="Figma" node-id="2601-5160" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/local_db_service.dart';
import '../widgets/ruang_aksi_components.dart';

class BuatPengajuanAksiKegiatanVolunteerScreen extends StatefulWidget {
  const BuatPengajuanAksiKegiatanVolunteerScreen({super.key});

  @override
  State<BuatPengajuanAksiKegiatanVolunteerScreen> createState() =>
      _BuatPengajuanAksiKegiatanVolunteerScreenState();
}

class _BuatPengajuanAksiKegiatanVolunteerScreenState
    extends State<BuatPengajuanAksiKegiatanVolunteerScreen> {
  final _nameCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _quotaCtrl = TextEditingController();
  final _waCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final Set<String> _selectedSdgs = {'SDG 12', 'SDG 17'};

  final _sdgOptions = const [
    'SDG 1: Tanpa Kemiskinan',
    'SDG 12: Konsumsi Bertanggung Jawab',
    'SDG 17: Kemitraan Tujuan',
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
      _nameCtrl.text = (draft['title'] ?? '').toString();
      _locationCtrl.text = (draft['location'] ?? '').toString();
      _dateCtrl.text = (draft['date'] ?? '').toString();
      _quotaCtrl.text = (draft['quota'] ?? '').toString();
      _waCtrl.text = (draft['waLink'] ?? '').toString();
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
      'title': _nameCtrl.text.trim(),
      'location': _locationCtrl.text.trim(),
      'date': _dateCtrl.text.trim(),
      'quota': _quotaCtrl.text.trim(),
      'waLink': _waCtrl.text.trim(),
      'desc': _descCtrl.text.trim(),
      'sdgs': _selectedSdgs.toList(),
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _dateCtrl.dispose();
    _quotaCtrl.dispose();
    _waCtrl.dispose();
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
                final quota = int.tryParse(_quotaCtrl.text.trim()) ?? 0;
                if (!FormValidator.validate(context, [
                  FormValidator.requiredText(_nameCtrl.text, 'Nama kegiatan', minLength: 8),
                  _selectedSdgs.isEmpty ? 'Pilih minimal 1 kategori SDG' : null,
                  FormValidator.requiredText(_locationCtrl.text, 'Lokasi kegiatan', minLength: 6),
                  FormValidator.requiredText(_dateCtrl.text, 'Tanggal & waktu kegiatan', minLength: 5),
                  quota < 1 ? 'Kuota relawan minimal 1 orang' : null,
                  FormValidator.requiredText(_waCtrl.text, 'Tautan grup WhatsApp', minLength: 10),
                  FormValidator.requiredText(_descCtrl.text, 'Deskripsi kegiatan', minLength: 20),
                ])) {
                  return;
                }
                await BackendService.submitCampaign(
                  type: 'volunteer',
                  title: _nameCtrl.text.trim(),
                  description: _descCtrl.text.trim(),
                  targetVolunteers: quota,
                  location: _locationCtrl.text.trim(),
                  eventDate: _dateCtrl.text.trim(),
                  sdgTags: _selectedSdgs.toList(),
                  groupWaLink: _waCtrl.text.trim(),
                );
                _submitted = true;
                await LocalDbService.clearDraft('campaign_draft');
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pengajuan kegiatan relawan berhasil dikirim!')),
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
              child: Text('Ajukan Kegiatan Relawan ✈',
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
                  Text('1. Informasi Dasar Kegiatan',
                      style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 10),
                  _field('Nama Kegiatan Kerelawanan *', _nameCtrl),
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
                        child: _sdgChip(label, active),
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
                  Text('2. Jadwal, Lokasi & Kuota',
                      style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
                  const SizedBox(height: 10),
                  _field('Lokasi Kegiatan Lapangan *', _locationCtrl),
                  const SizedBox(height: 10),
                  _field('Tanggal & Jam Pelaksanaan *', _dateCtrl),
                  const SizedBox(height: 10),
                  _field('Target Kuota Relawan *', _quotaCtrl),
                  const SizedBox(height: 10),
                  _field('Tautan Grup WhatsApp Relawan (Private) *', _waCtrl),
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
                      Text('3. Instruksi Kegiatan',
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
                  _field('Deskripsi & Panduan Partisipasi *', _descCtrl, maxLines: 4),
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
            child: GestureDetector(
              onTap: () async {
                await _saveDraft();
                if (context.mounted) {
                  Navigator.of(context)
                      .pushReplacementNamed('/buat-pengajuan-aksi-kampanye-donasi');
                }
              },
              child: Container(
                height: 40,
                alignment: Alignment.center,
                child: Text('Kampanye Donasi',
                    style: raFont(12, FontWeight.w600, DesignTokens.textSecondary)),
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.center,
              child: Text('Kegiatan Volunteer',
                  style: raFont(12, FontWeight.w700, const Color(0xFF356A3D))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sdgChip(String label, bool active) {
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
