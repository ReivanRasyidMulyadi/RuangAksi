/// <code-connect file="Figma" node-id="2601-2537" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../widgets/ruang_aksi_components.dart';

class DaftarRelawanScreen extends StatefulWidget {
  const DaftarRelawanScreen({super.key});

  @override
  State<DaftarRelawanScreen> createState() => _DaftarRelawanScreenState();
}

class _DaftarRelawanScreenState extends State<DaftarRelawanScreen> {
  final _waCtrl = TextEditingController(
      text: DemoSession.current.phone == '-'
          ? ''
          : DemoSession.current.phone.replaceFirst(RegExp(r'^\+?62\s*'), ''));
  final _motivationCtrl = TextEditingController();
  String _selectedDivision = 'Logistik';
  bool _commitTime = true;
  bool _commitGear = true;

  @override
  void dispose() {
    _waCtrl.dispose();
    _motivationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = DemoSession.activeCampaign;
    final tags = ((active?['sdg_tags'] ?? active?['kategori_sdg']) as List?)
            ?.map((e) => e.toString())
            .join(' • ') ??
        'Kegiatan Relawan';

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Daftar Relawan'),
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
            height: 48,
            child: ElevatedButton(
              onPressed: () async {
                if (!FormValidator.validate(context, [
                  FormValidator.whatsapp(_waCtrl.text),
                  FormValidator.requiredText(
                      _motivationCtrl.text, 'Motivasi & Pengalaman',
                      minLength: 20),
                  !(_commitTime && _commitGear)
                      ? 'Centang semua pernyataan komitmen relawan terlebih dahulu'
                      : null,
                ])) {
                  return;
                }
                final res = await BackendService.registerVolunteer(
                  division: _selectedDivision,
                  whatsapp: _waCtrl.text.trim(),
                  motivation: _motivationCtrl.text.trim(),
                );
                if (context.mounted) {
                  Navigator.of(context).pushNamed(
                    '/konfirmasi-pendaftaran-relawan',
                    arguments: res,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Kirim Pendaftaran',
                      style: raFont(14, FontWeight.w700, Colors.white)),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward, size: 16, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CampaignMiniCard(badgeText: tags),
            const SizedBox(height: 12),
            _buildVolunteerProfileCard(),
            const SizedBox(height: 12),
            _buildFormCard(),
            const SizedBox(height: 12),
            _buildCommitmentCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildVolunteerProfileCard() {
    return SectionCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFFECFDF3),
                child: Text(
                  DemoSession.initials,
                  style: const TextStyle(
                      color: Color(0xFF356A3D), fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Data Diri Relawan',
                      style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                  Text(
                    DemoSession.current.uid.isNotEmpty ? 'Akun Terdaftar' : 'Calon Relawan',
                    style: raFont(11, FontWeight.w600, const Color(0xFF356A3D)),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 18),
          _infoRow('Nama Lengkap', DemoSession.current.name),
          const SizedBox(height: 6),
          _infoRow('Email', DemoSession.current.email),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary)),
        Text(value, style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
      ],
    );
  }

  Widget _buildFormCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Nomor WhatsApp Aktif *',
              style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 6),
          TextField(
            controller: _waCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              prefixText: '+62  ',
              filled: true,
              fillColor: DesignTokens.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Pilih Divisi Penugasan *',
              style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _selectedDivision,
            decoration: InputDecoration(
              filled: true,
              fillColor: DesignTokens.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            items: const [
              'Logistik',
              'Dokumentasi',
              'Konsumsi & P3K',
              'Lapangan',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedDivision = v);
            },
          ),
          const SizedBox(height: 14),
          Text('Motivasi Singkat Bergabung *',
              style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 6),
          TextField(
            controller: _motivationCtrl,
            maxLines: 3,
            style: raFont(12, FontWeight.w400, DesignTokens.textPrimary),
            decoration: InputDecoration(
              hintText: 'Ceritakan alasan dan pengalaman Anda mengikuti aksi ini...',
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

  Widget _buildCommitmentCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Komitmen Relawan',
              style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
          CheckboxListTile(
            value: _commitTime,
            onChanged: (v) => setState(() => _commitTime = v ?? false),
            contentPadding: EdgeInsets.zero,
            activeColor: const Color(0xFF356A3D),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Saya berkomitmen hadir tepat waktu dan mematuhi protokol keselamatan lapangan.',
              style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
            ),
          ),
          CheckboxListTile(
            value: _commitGear,
            onChanged: (v) => setState(() => _commitGear = v ?? false),
            contentPadding: EdgeInsets.zero,
            activeColor: const Color(0xFF356A3D),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'Saya bersedia mengikuti arahan koordinator lapangan dan menjaga barang bawaan pribadi.',
              style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
