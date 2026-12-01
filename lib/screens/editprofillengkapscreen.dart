/// <code-connect file="Figma" node-id="2601-3154" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../services/local_db_service.dart';
import '../widgets/ruang_aksi_components.dart';

class EditProfilLengkapScreen extends StatefulWidget {
  const EditProfilLengkapScreen({super.key});

  @override
  State<EditProfilLengkapScreen> createState() =>
      _EditProfilLengkapScreenState();
}

class _EditProfilLengkapScreenState extends State<EditProfilLengkapScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _waCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _bioCtrl;
  late bool _isFemale;
  PickedPhoto? _avatarPhoto;
  late String _selectedProvince;
  late String _selectedCity;
  late final Set<String> _selectedCategories;
  bool _saving = false;
  bool _savedSuccessfully = false;

  static const Map<String, List<String>> _regions = {
    'DKI Jakarta': [
      'Jakarta Pusat',
      'Jakarta Utara',
      'Jakarta Selatan',
      'Jakarta Barat',
      'Jakarta Timur',
      'Kepulauan Seribu',
    ],
    'Jawa Barat': [
      'Bandung',
      'Bekasi',
      'Bogor',
      'Depok',
      'Cimahi',
      'Karawang',
    ],
    'Banten': [
      'Tangerang',
      'Tangerang Selatan',
      'Serang',
      'Cilegon',
    ],
    'Jawa Tengah': [
      'Semarang',
      'Surakarta',
      'Magelang',
      'Purwokerto',
      'Pekalongan',
    ],
    'DI Yogyakarta': [
      'Yogyakarta',
      'Sleman',
      'Bantul',
      'Kulon Progo',
      'Gunungkidul',
    ],
    'Jawa Timur': [
      'Surabaya',
      'Malang',
      'Sidoarjo',
      'Gresik',
      'Banyuwangi',
    ],
    'Sumatera Utara': [
      'Medan',
      'Binjai',
      'Deli Serdang',
      'Pematangsiantar',
    ],
    'Sulawesi Selatan': [
      'Makassar',
      'Gowa',
      'Maros',
      'Parepare',
    ],
    'Bali': [
      'Denpasar',
      'Badung',
      'Gianyar',
      'Buleleng',
    ],
  };

  final _categories = const [
    'SDG 1: Tanpa Kemiskinan',
    'SDG 12: Konsumsi Bertanggung Jawab',
    'SDG 17: Kemitraan',
    'Bantuan Bencana',
    'Pendidikan & Sosial',
  ];

  @override
  void initState() {
    super.initState();
    final cur = DemoSession.current;
    _nameCtrl = TextEditingController(
        text: cur.name == 'Pengguna RuangAksi' ? '' : cur.name);
    _waCtrl = TextEditingController(
        text: cur.phone == '-'
            ? ''
            : cur.phone.replaceFirst(RegExp(r'^\+?62\s*'), ''));
    _addressCtrl = TextEditingController(text: cur.address);
    _bioCtrl = TextEditingController(text: cur.bio);
    _isFemale = cur.gender != 'Laki-laki';
    _selectedCategories = Set<String>.from(cur.interests);

    final parts = cur.domicile.split(',').map((e) => e.trim()).toList();
    if (parts.length >= 2 && _regions.containsKey(parts[1])) {
      _selectedProvince = parts[1];
      _selectedCity = parts[0];
    } else {
      _selectedProvince = '';
      _selectedCity = '';
    }
    _restoreUnsavedDraft();
  }

  Future<void> _restoreUnsavedDraft() async {
    final draft = await LocalDbService.getDraft('edit_profile_draft');
    if (draft == null || !mounted) return;
    setState(() {
      if ((draft['nama'] ?? '').toString().isNotEmpty) {
        _nameCtrl.text = draft['nama'].toString();
      }
      if ((draft['wa'] ?? '').toString().isNotEmpty) {
        _waCtrl.text = draft['wa'].toString();
      }
      if ((draft['address'] ?? '').toString().isNotEmpty) {
        _addressCtrl.text = draft['address'].toString();
      }
      if ((draft['bio'] ?? '').toString().isNotEmpty) {
        _bioCtrl.text = draft['bio'].toString();
      }
      if ((draft['province'] ?? '').toString().isNotEmpty) {
        _selectedProvince = draft['province'].toString();
      }
      if ((draft['city'] ?? '').toString().isNotEmpty) {
        _selectedCity = draft['city'].toString();
      }
      if (draft['isFemale'] is bool) _isFemale = draft['isFemale'] as bool;
      if (draft['interests'] is List) {
        _selectedCategories
          ..clear()
          ..addAll((draft['interests'] as List).map((e) => e.toString()));
      }
    });
  }

  void _saveUnsavedDraft() {
    LocalDbService.saveDraft('edit_profile_draft', {
      'nama': _nameCtrl.text.trim(),
      'wa': _waCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'bio': _bioCtrl.text.trim(),
      'province': _selectedProvince,
      'city': _selectedCity,
      'isFemale': _isFemale,
      'interests': _selectedCategories.toList(),
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _waCtrl.dispose();
    _addressCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickProvince() async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: _regions.keys
              .map((prov) => ListTile(
                    title: Text(prov, style: raFont(13.5, FontWeight.w600, DesignTokens.textPrimary)),
                    trailing: _selectedProvince == prov
                        ? const Icon(Icons.check, color: Color(0xFF356A3D))
                        : null,
                    onTap: () => Navigator.of(ctx).pop(prov),
                  ))
              .toList(),
        ),
      ),
    );
    if (chosen != null && mounted) {
      setState(() {
        _selectedProvince = chosen;
        final cities = _regions[chosen] ?? [];
        _selectedCity = cities.isNotEmpty ? cities.first : '';
      });
    }
  }

  Future<void> _pickCity() async {
    final cities = _regions[_selectedProvince];
    if (cities == null || cities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih Provinsi Domisili terlebih dahulu')),
      );
      return;
    }
    final chosen = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: cities
              .map((city) => ListTile(
                    title: Text(city, style: raFont(13.5, FontWeight.w600, DesignTokens.textPrimary)),
                    trailing: _selectedCity == city
                        ? const Icon(Icons.check, color: Color(0xFF356A3D))
                        : null,
                    onTap: () => Navigator.of(ctx).pop(city),
                  ))
              .toList(),
        ),
      ),
    );
    if (chosen != null && mounted) {
      setState(() => _selectedCity = chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !_savedSuccessfully) _saveUnsavedDraft();
      },
      child: Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Edit Profil Lengkap'),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFECEFF3))),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _saving
                      ? null
                      : () async {
                          if (!FormValidator.validate(context, [
                            FormValidator.requiredText(_nameCtrl.text, 'Nama lengkap', minLength: 3),
                            FormValidator.whatsapp(_waCtrl.text),
                            _selectedProvince.isEmpty ? 'Pilih provinsi domisili terlebih dahulu' : null,
                            _selectedCity.isEmpty ? 'Pilih kota/kabupaten terlebih dahulu' : null,
                            FormValidator.requiredText(_addressCtrl.text, 'Alamat singkat', minLength: 5),
                            FormValidator.requiredText(_bioCtrl.text, 'Bio singkat', minLength: 10),
                            _selectedCategories.isEmpty
                                ? 'Pilih minimal 1 kategori aksi sosial'
                                : null,
                          ])) {
                            return;
                          }
                          setState(() => _saving = true);
                          final digits = _waCtrl.text.replaceAll(RegExp(r'\D'), '');
                          final waFormatted = digits.startsWith('62')
                              ? '+$digits'
                              : '+62 ${digits.replaceFirst(RegExp(r'^0'), '')}';
                          await BackendService.updateProfile(
                            fullName: _nameCtrl.text.trim(),
                            whatsapp: waFormatted,
                            domicile: '$_selectedCity, $_selectedProvince',
                            address: _addressCtrl.text.trim(),
                            bio: _bioCtrl.text.trim(),
                            gender: _isFemale ? 'Perempuan' : 'Laki-laki',
                            interests: _selectedCategories.toList(),
                            avatarBytes: _avatarPhoto?.bytes,
                          );
                          await LocalDbService.clearDraft('edit_profile_draft');
                          _savedSuccessfully = true;
                          if (!mounted) return;
                          setState(() => _saving = false);
                          if (context.mounted) {
                            Navigator.of(context)
                                .pushReplacementNamed('/profil-setelah-disimpan');
                          }
                        },
                  icon: const Icon(Icons.save_outlined, size: 17),
                  label: Text(
                    _saving ? 'Menyimpan...' : 'Simpan Perubahan',
                    style: raFont(13.5, FontWeight.w700, Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF356A3D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              TextButton(
                onPressed: () async {
                  _savedSuccessfully = true;
                  await LocalDbService.clearDraft('edit_profile_draft');
                  if (context.mounted) Navigator.of(context).pop();
                },
                child: Text('Batal',
                    style: raFont(12.5, FontWeight.w600, DesignTokens.textSecondary)),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildAvatarSection(),
            const SizedBox(height: 14),
            _buildPersonalInfoCard(),
            const SizedBox(height: 14),
            _buildDomicileCard(),
            const SizedBox(height: 14),
            _buildInterestsCard(),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Keamanan Terjamin: Data pribadimu terlindungi dan hanya dibagikan ke koordinator aksi yang telah kamu daftarkan secara resmi.',
                style: raFont(11, FontWeight.w500, const Color(0xFF92400E)),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildAvatarSection() {
    final existingAvatar = _avatarPhoto?.bytes ?? DemoSession.avatarBytes;
    return SectionCard(
      child: Column(
        children: [
          GestureDetector(
            onTap: () async {
              final picked = await pickPhotoFromGallery();
              if (picked != null && mounted) setState(() => _avatarPhoto = picked);
            },
            child: CircleAvatar(
              radius: 36,
              backgroundColor: const Color(0xFFECFDF3),
              backgroundImage:
                  existingAvatar != null ? MemoryImage(existingAvatar) : null,
              child: existingAvatar == null
                  ? Text(
                      DemoSession.initials,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF356A3D),
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: () async {
              final picked = await pickPhotoFromGallery();
              if (picked != null && mounted) setState(() => _avatarPhoto = picked);
            },
            icon: const Icon(Icons.camera_alt_outlined, size: 15),
            label: Text('Ubah Foto Profil',
                style: raFont(12, FontWeight.w600, const Color(0xFF356A3D))),
          ),
          Text(
            'Gunakan foto asli dengan wajah jelas untuk memudahkan identifikasi saat bertugas di lapangan. (Maks. 5 MB, JPG/PNG)',
            textAlign: TextAlign.center,
            style: raFont(11, FontWeight.w400, DesignTokens.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Informasi Pribadi',
              style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 12),
          _field('Nama Lengkap', _nameCtrl),
          const SizedBox(height: 10),
          Text('Alamat Email',
              style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF1F4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.mail_outline, size: 16, color: DesignTokens.textSecondary),
                const SizedBox(width: 8),
                Text(DemoSession.current.email,
                    style: raFont(12.5, FontWeight.w600, DesignTokens.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _field('Nomor WhatsApp Aktif', _waCtrl, prefix: '+62 '),
          const SizedBox(height: 12),
          Text('Jenis Kelamin',
              style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
          const SizedBox(height: 6),
          Row(
            children: [
              _genderBtn('Perempuan', _isFemale, () => setState(() => _isFemale = true)),
              const SizedBox(width: 8),
              _genderBtn('Laki-laki', !_isFemale, () => setState(() => _isFemale = false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _genderBtn(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: active ? const Color(0xFF356A3D) : DesignTokens.background,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(label,
              style: raFont(12.5, FontWeight.w600,
                  active ? Colors.white : DesignTokens.textPrimary)),
        ),
      ),
    );
  }

  Widget _buildDomicileCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Domisili & Lokasi Aksi',
              style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 10),
          _selectDropdown(
            'Provinsi Domisili',
            _selectedProvince.isEmpty ? 'Pilih Provinsi' : _selectedProvince,
            _selectedProvince.isNotEmpty,
            _pickProvince,
          ),
          const SizedBox(height: 10),
          _selectDropdown(
            'Kota / Kabupaten',
            _selectedCity.isEmpty ? 'Pilih Kota / Kabupaten' : _selectedCity,
            _selectedCity.isNotEmpty,
            _pickCity,
          ),
          const SizedBox(height: 10),
          _field('Alamat Singkat', _addressCtrl),
        ],
      ),
    );
  }

  Widget _selectDropdown(
      String label, String val, bool hasValue, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
        const SizedBox(height: 5),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  val,
                  style: raFont(
                    12.5,
                    hasValue ? FontWeight.w600 : FontWeight.w400,
                    hasValue ? DesignTokens.textPrimary : DesignTokens.textSecondary,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInterestsCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Kategori Aksi yang Diminati',
              style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories.map((c) {
              final active = _selectedCategories.contains(c);
              return GestureDetector(
                onTap: () => setState(() {
                  active ? _selectedCategories.remove(c) : _selectedCategories.add(c);
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: active ? const Color(0xFF356A3D) : DesignTokens.background,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    c,
                    style: raFont(11.5, FontWeight.w600,
                        active ? Colors.white : DesignTokens.textPrimary),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          _field('Bio / Motivasi Relawan', _bioCtrl, maxLines: 3),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl,
      {String? prefix, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          style: raFont(12.5, FontWeight.w500, DesignTokens.textPrimary),
          decoration: InputDecoration(
            prefixText: prefix,
            filled: true,
            fillColor: DesignTokens.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          ),
        ),
      ],
    );
  }
}
