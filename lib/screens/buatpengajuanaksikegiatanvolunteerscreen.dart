/// <code-connect file="Figma" node-id="2601-5160" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/supabase_service.dart';
import '../widgets/ruang_aksi_components.dart';

class BuatPengajuanAksiKegiatanVolunteerScreen extends StatefulWidget {
  const BuatPengajuanAksiKegiatanVolunteerScreen({super.key});

  @override
  State<BuatPengajuanAksiKegiatanVolunteerScreen> createState() =>
      _BuatPengajuanAksiKegiatanVolunteerScreenState();
}

class _BuatPengajuanAksiKegiatanVolunteerScreenState
    extends State<BuatPengajuanAksiKegiatanVolunteerScreen> {
  final _nameCtrl = TextEditingController(
      text: 'Aksi Tanam 1.000 Mangrove & Konservasi Muara');
  final _locationCtrl =
      TextEditingController(text: 'Ekowisata Mangrove PIK, Kapuk Muara, Jakarta Utara');
  final _quotaCtrl = TextEditingController(text: '30');
  final _waCtrl = TextEditingController(text: 'https://chat.whatsapp.com/Gk892LxM...');
  final _descCtrl = TextEditingController(
      text: 'Halo Teman Aksi! Kami mengajakmu terjun langsung merestorasi sabuk hijau muara Jakarta. Briefing teknis dimulai pukul 07:30 tepat di Dermaga C.');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _quotaCtrl.dispose();
    _waCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  FormValidator.requiredText(_locationCtrl.text, 'Lokasi kegiatan', minLength: 6),
                  quota < 1 ? 'Kuota relawan minimal 1 orang' : null,
                  FormValidator.requiredText(_waCtrl.text, 'Tautan grup WhatsApp', minLength: 10),
                  FormValidator.requiredText(_descCtrl.text, 'Deskripsi kegiatan', minLength: 20),
                ])) {
                  return;
                }
                await SupabaseService.submitCampaign(
                  type: 'volunteer',
                  title: _nameCtrl.text.trim(),
                  description: _descCtrl.text.trim(),
                  targetVolunteers: quota,
                  location: _locationCtrl.text.trim(),
                );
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
                    children: [
                      _sdgChip('SDG 13: Aksi Iklim', true),
                      _sdgChip('SDG 14: Ekosistem Laut', true),
                      _sdgChip('SDG 17: Kemitraan Tujuan', false),
                    ],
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
                        onPressed: () => Navigator.of(context).pushNamed(
                            '/buat-pengajuan-aksi-modal-asistensi-gemini-ai'),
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
              onTap: () => Navigator.of(context)
                  .pushReplacementNamed('/buat-pengajuan-aksi-kampanye-donasi'),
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
