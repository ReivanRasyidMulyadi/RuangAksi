/// <code-connect file="Figma" node-id="2601-2537" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/supabase_service.dart';
import '../widgets/ruang_aksi_components.dart';

class DaftarRelawanScreen extends StatefulWidget {
  const DaftarRelawanScreen({super.key});

  @override
  State<DaftarRelawanScreen> createState() => _DaftarRelawanScreenState();
}

class _DaftarRelawanScreenState extends State<DaftarRelawanScreen> {
  final _waCtrl = TextEditingController(text: '812-9876-5432');
  final _motivationCtrl = TextEditingController(
      text: 'Saya aktif dalam kegiatan pelestarian pesisir dan ingin berkontribusi langsung dalam pengelolaan bibit mangrove serta distribusi perlengkapan regu penanaman.');
  String _selectedDivision = 'Logistik (Sisa 4 Kuota)';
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
                  FormValidator.requiredText(_motivationCtrl.text, 'Motivasi & Pengalaman', minLength: 20),
                  !(_commitTime && _commitGear)
                      ? 'Centang semua pernyataan komitmen relawan terlebih dahulu'
                      : null,
                ])) {
                  return;
                }
                await SupabaseService.registerVolunteer(
                  division: _selectedDivision,
                  whatsapp: _waCtrl.text,
                  motivation: _motivationCtrl.text,
                );
                if (context.mounted) {
                  Navigator.of(context)
                      .pushNamed('/konfirmasi-pendaftaran-relawan');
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
            const CampaignMiniCard(
              badgeText: 'SDG 13: Iklim • SDG 15',
              title: 'Aksi Tanam 1.000 Mangrove & Bersih Pantai Muara',
              organizer: 'Komunitas Hijau Lestari',
            ),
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
              const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFFECFDF3),
                child: Text('NP',
                    style: TextStyle(
                        color: Color(0xFF356A3D), fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Data Diri Relawan',
                      style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                  Text('Terverifikasi',
                      style: raFont(11, FontWeight.w600, const Color(0xFF356A3D))),
                ],
              ),
            ],
          ),
          const Divider(height: 18),
          _infoRow('Nama Lengkap', 'Nadya Putri'),
          const SizedBox(height: 6),
          _infoRow('Email', 'nadya.putri@email.com'),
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
              'Logistik (Sisa 4 Kuota)',
              'Dokumentasi (Sisa 3)',
              'Konsumsi & P3K (Sisa 5)',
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
              'Saya berkomitmen hadir tepat waktu (07.30 WIB) dan mematuhi protokol keselamatan lapangan.',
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
              'Saya bersedia membawa tumbler pribadi dan 1 set pakaian ganti untuk penanaman lumpur.',
              style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
