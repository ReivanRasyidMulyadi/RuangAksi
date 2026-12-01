/// <code-connect file="Figma" node-id="2601-4672" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/local_db_service.dart';
import '../widgets/ruang_aksi_components.dart';

class DaftarkanKomunitasLangkah1ProfilScreen extends StatefulWidget {
  const DaftarkanKomunitasLangkah1ProfilScreen({super.key});

  @override
  State<DaftarkanKomunitasLangkah1ProfilScreen> createState() =>
      _DaftarkanKomunitasLangkah1ProfilScreenState();
}

class _DaftarkanKomunitasLangkah1ProfilScreenState
    extends State<DaftarkanKomunitasLangkah1ProfilScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _waCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _mapsCtrl = TextEditingController();
  final Set<String> _selectedCats = {};
  PickedPhoto? _logoPhoto;

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final saved = await LocalDbService.getDraft('community_step1');
    final draft = saved ?? DemoSession.communityDraft;
    if (draft.isEmpty || !mounted) return;
    setState(() {
      _nameCtrl.text = (draft['name'] ?? '').toString();
      _descCtrl.text = (draft['description'] ?? '').toString();
      _waCtrl.text = (draft['whatsappRaw'] ?? draft['whatsapp'] ?? '')
          .toString()
          .replaceFirst(RegExp(r'^\+?62\s*'), '');
      _addressCtrl.text = (draft['address'] ?? '').toString();
      _mapsCtrl.text = (draft['maps'] ?? '').toString();
      final catStr = (draft['category'] ?? '').toString();
      if (catStr.isNotEmpty) {
        _selectedCats
          ..clear()
          ..addAll(catStr.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty));
      }
    });
  }

  Future<void> _persistDraft() async {
    final name = _nameCtrl.text.trim();
    final cat = _selectedCats.join(', ');
    final desc = _descCtrl.text.trim();
    final waRaw = _waCtrl.text.trim();
    final address = _addressCtrl.text.trim();
    final maps = _mapsCtrl.text.trim();

    DemoSession.communityDraft['name'] = name;
    DemoSession.communityDraft['category'] = cat;
    DemoSession.communityDraft['description'] = desc;
    DemoSession.communityDraft['whatsapp'] = waRaw.isNotEmpty ? '+62 $waRaw' : '';
    DemoSession.communityDraft['address'] = address;
    DemoSession.communityDraft['maps'] = maps;

    await LocalDbService.saveDraft('community_step1', {
      'name': name,
      'category': cat,
      'description': desc,
      'whatsappRaw': waRaw,
      'address': address,
      'maps': maps,
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _waCtrl.dispose();
    _addressCtrl.dispose();
    _mapsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _persistDraft();
      },
      child: Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Daftarkan Komunitas'),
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
                  FormValidator.requiredText(_nameCtrl.text, 'Nama komunitas', minLength: 3),
                  _selectedCats.isEmpty ? 'Pilih minimal 1 kategori komunitas' : null,
                  FormValidator.requiredText(_descCtrl.text, 'Deskripsi komunitas', minLength: 15),
                  FormValidator.whatsapp(_waCtrl.text, label: 'WhatsApp admin'),
                  FormValidator.requiredText(_addressCtrl.text, 'Alamat sekretariat', minLength: 10),
                ])) {
                  return;
                }
                await _persistDraft();
                if (context.mounted) {
                  Navigator.of(context)
                      .pushNamed('/daftarkan-komunitas-langkah2-rekening');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('Lanjut ke Rekening →',
                  style: raFont(13.5, FontWeight.w700, Colors.white)),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const CommunityStepperHeader(activeStep: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Langkah Awal Kurasi: Lengkapi data dasar komunitasmu agar relawan dan donatur dapat mengenal gerakanmu dengan baik.',
                      style: raFont(11.5, FontWeight.w500, const Color(0xFF0369A1)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: const Color(0xFFECFDF3),
                              backgroundImage: _logoPhoto != null
                                  ? MemoryImage(_logoPhoto!.bytes)
                                  : null,
                              child: _logoPhoto == null
                                  ? const Icon(Icons.eco, color: Color(0xFF356A3D))
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Logo / Ikon Komunitas',
                                      style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
                                  Text(
                                      _logoPhoto?.name ?? 'Format PNG, JPG maksimal 2 MB',
                                      style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
                                ],
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final picked = await pickPhotoFromGallery();
                                if (picked != null && mounted) {
                                  setState(() => _logoPhoto = picked);
                                }
                              },
                              icon: const Icon(Icons.upload, size: 15),
                              label: const Text('Unggah'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _field('Nama Komunitas *', _nameCtrl),
                        const SizedBox(height: 12),
                        Text('Kategori Gerakan *',
                            style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            'Lingkungan & SDG 13',
                            'Pendidikan',
                            'Sosial Bencana',
                            'Kesehatan',
                            'Fauna & Satwa',
                          ].map((c) {
                            final active = _selectedCats.contains(c);
                            return GestureDetector(
                              onTap: () => setState(() =>
                                  active ? _selectedCats.remove(c) : _selectedCats.add(c)),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: active ? const Color(0xFF356A3D) : DesignTokens.background,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(c,
                                    style: raFont(11, FontWeight.w600,
                                        active ? Colors.white : DesignTokens.textPrimary)),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        _field('Deskripsi Komunitas *', _descCtrl, maxLines: 3),
                        const SizedBox(height: 12),
                        _field('Nomor WhatsApp Admin *', _waCtrl, prefix: '+62 '),
                        const SizedBox(height: 12),
                        _field('Alamat Posko / Sekretariat *', _addressCtrl, maxLines: 2),
                        const SizedBox(height: 12),
                        _field('Titik Koordinat / Tautan Maps', _mapsCtrl),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl,
      {String? prefix, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          style: raFont(12, FontWeight.w500, DesignTokens.textPrimary),
          decoration: InputDecoration(
            prefixText: prefix,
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
