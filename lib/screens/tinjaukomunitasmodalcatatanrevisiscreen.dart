/// <code-connect file="Figma" node-id="2601-8458" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/supabase_service.dart';
import '../widgets/ruang_aksi_components.dart';

class TinjauKomunitasModalCatatanRevisiScreen extends StatefulWidget {
  const TinjauKomunitasModalCatatanRevisiScreen({super.key});

  @override
  State<TinjauKomunitasModalCatatanRevisiScreen> createState() =>
      _TinjauKomunitasModalCatatanRevisiScreenState();
}

class _TinjauKomunitasModalCatatanRevisiScreenState
    extends State<TinjauKomunitasModalCatatanRevisiScreen> {
  int _reasonIdx = 0;
  final _noteCtrl = TextEditingController(
      text: 'Mohon unggah ulang foto Akta Kemenkumham halaman 1-3 dengan pencahayaan jelas tanpa pantulan cahaya.');

  final _reasons = const [
    'Dokumen legalitas / KTP tidak terbaca atau buram',
    'Nama pemilik rekening tidak sesuai dengan nama entitas yayasan',
    'Alamat domisili atau sekretariat tidak valid / tidak lengkap',
    'Lainnya',
  ];

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4B5563),
      appBar: const RuangAksiAppBar(title: 'Tinjau Berkas Komunitas'),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: SectionCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Tolak atau Minta Revisi Berkas?',
                    style: raFont(15.5, FontWeight.w700, DesignTokens.textPrimary)),
                const SizedBox(height: 4),
                Text(
                  'Komunitas Yayasan Bahari Lestari akan menerima pemberitahuan otomatis via WhatsApp dan email resmi.',
                  style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
                ),
                const SizedBox(height: 12),
                Text('Pilih Alasan Penolakan / Revisi *',
                    style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                const SizedBox(height: 6),
                ...List.generate(_reasons.length, (i) {
                  final selected = _reasonIdx == i;
                  return InkWell(
                    onTap: () => setState(() => _reasonIdx = i),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: selected ? const Color(0xFFFEF2F2) : DesignTokens.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: selected ? DesignTokens.error : Colors.transparent),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 16,
                            color: selected ? DesignTokens.error : DesignTokens.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_reasons[i],
                                style: raFont(11.5, FontWeight.w600, DesignTokens.textPrimary)),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                Text('Catatan Perbaikan untuk Komunitas *',
                    style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 3,
                  style: raFont(11.5, FontWeight.w400, DesignTokens.textPrimary),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: DesignTokens.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!FormValidator.validate(context, [
                        FormValidator.requiredText(_noteCtrl.text, 'Catatan perbaikan', minLength: 10),
                      ])) {
                        return;
                      }
                      await SupabaseService.updateStatus(
                        'communities',
                        DemoSession.activeModerationId ?? 'KOM-2025-001',
                        'rejected',
                      );
                      if (context.mounted) {
                        Navigator.of(context).pushReplacementNamed(
                            '/dashboard-moderasi-tab-komunitas');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DesignTokens.error,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text('✈ Kirim Penolakan & Minta Revisi',
                        style: raFont(12.5, FontWeight.w700, Colors.white)),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Kembali ke Peninjauan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
