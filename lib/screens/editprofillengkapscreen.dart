/// <code-connect file="Figma" node-id="2601-3154" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../widgets/ruang_aksi_components.dart';

class EditProfilLengkapScreen extends StatefulWidget {
  const EditProfilLengkapScreen({super.key});

  @override
  State<EditProfilLengkapScreen> createState() =>
      _EditProfilLengkapScreenState();
}

class _EditProfilLengkapScreenState extends State<EditProfilLengkapScreen> {
  final _nameCtrl = TextEditingController(
      text: DemoSession.current.name == 'Pengguna RuangAksi'
          ? ''
          : DemoSession.current.name);
  final _waCtrl = TextEditingController(
      text: DemoSession.current.phone == '-'
          ? ''
          : DemoSession.current.phone.replaceFirst('+62 ', ''));
  final _addressCtrl = TextEditingController();
  final _bioCtrl = TextEditingController(text: DemoSession.current.bio);
  bool _isFemale = true;
  PickedPhoto? _avatarPhoto;
  final Set<String> _selectedCategories = {
    'Lingkungan & SDG 13',
    'Pendidikan Anak Pesisir',
  };

  final _categories = const [
    'Lingkungan & SDG 13',
    'Pendidikan Anak Pesisir',
    'Bantuan Bencana',
    'Kesehatan Masyarakat',
    'Pemberdayaan UMKM',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _waCtrl.dispose();
    _addressCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  onPressed: () async {
                    if (!FormValidator.validate(context, [
                      FormValidator.requiredText(_nameCtrl.text, 'Nama lengkap', minLength: 3),
                      FormValidator.whatsapp(_waCtrl.text),
                      FormValidator.requiredText(_addressCtrl.text, 'Alamat lengkap', minLength: 8),
                      FormValidator.requiredText(_bioCtrl.text, 'Bio singkat', minLength: 10),
                      _selectedCategories.isEmpty
                          ? 'Pilih minimal 1 kategori aksi sosial'
                          : null,
                    ])) {
                      return;
                    }
                    await BackendService.updateProfile(
                      fullName: _nameCtrl.text.trim(),
                      whatsapp: '+62 ${_waCtrl.text.trim()}',
                      domicile: 'Jakarta Utara, DKI Jakarta',
                      bio: _bioCtrl.text.trim(),
                      avatarBytes: _avatarPhoto?.bytes,
                    );
                    if (context.mounted) {
                      Navigator.of(context)
                          .pushReplacementNamed('/profil-setelah-disimpan');
                    }
                  },
                  icon: const Icon(Icons.save_outlined, size: 17),
                  label: Text('Simpan Perubahan',
                      style: raFont(13.5, FontWeight.w700, Colors.white)),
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
                onPressed: () => Navigator.of(context).pop(),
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
                'Keamanan Terjamin: Data pribadimu terlindungi dengan enkripsi 256-bit dan hanya dibagikan ke koordinator aksi yang telah kamu daftarkan secara resmi.',
                style: raFont(11, FontWeight.w500, const Color(0xFF92400E)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarSection() {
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
                  _avatarPhoto != null ? MemoryImage(_avatarPhoto!.bytes) : null,
              child: _avatarPhoto == null
                  ? const Text('NP',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF356A3D)))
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
          _readDropdown('Provinsi Domisili', 'DKI Jakarta'),
          const SizedBox(height: 10),
          _readDropdown('Kota / Kabupaten', 'Jakarta Utara'),
          const SizedBox(height: 10),
          _field('Alamat Singkat', _addressCtrl),
        ],
      ),
    );
  }

  Widget _readDropdown(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: DesignTokens.background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(val, style: raFont(12.5, FontWeight.w600, DesignTokens.textPrimary)),
              const Icon(Icons.keyboard_arrow_down, size: 18),
            ],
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
