/// <code-connect file="Figma" node-id="2601-6319" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../widgets/ruang_aksi_components.dart';

class KelolaKontribusiDialogPenolakanRelawanScreen extends StatefulWidget {
  const KelolaKontribusiDialogPenolakanRelawanScreen({super.key});

  @override
  State<KelolaKontribusiDialogPenolakanRelawanScreen> createState() =>
      _KelolaKontribusiDialogPenolakanRelawanScreenState();
}

class _KelolaKontribusiDialogPenolakanRelawanScreenState
    extends State<KelolaKontribusiDialogPenolakanRelawanScreen> {
  int _reasonIdx = 0;
  final _noteCtrl = TextEditingController();
  final _reasons = const [
    'Kuota divisi sudah terpenuhi',
    'Kualifikasi/keahlian belum sesuai kebutuhan divisi',
    'Jadwal dan komitmen waktu tidak cocok',
    'Lainnya',
  ];

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> item = args is Map<String, dynamic>
        ? args
        : (DemoSession.activeModerationItem ?? {});
    final regId = (item['reg_id'] ?? item['id'] ?? '').toString();
    final name = (item['volunteer_name'] ?? 'Calon Relawan').toString();
    final title = (item['title'] ?? 'Kegiatan Relawan').toString();

    return Scaffold(
      backgroundColor: const Color(0xFF4B5563),
      appBar: const RuangAksiAppBar(title: 'Kelola Kontribusi'),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: SectionCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Center(
                  child: CircleAvatar(
                    radius: 26,
                    backgroundColor: Color(0xFFFEF2F2),
                    child: Icon(Icons.person_off_outlined,
                        color: DesignTokens.error, size: 26),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text('Tolak Pendaftaran Relawan?',
                      style: raFont(16, FontWeight.w700, DesignTokens.textPrimary)),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    'Anda akan menolak pendaftaran dari $name untuk kegiatan "$title".',
                    textAlign: TextAlign.center,
                    style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Pilih Alasan Penolakan *',
                    style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                const SizedBox(height: 6),
                ...List.generate(_reasons.length, (i) {
                  final selected = _reasonIdx == i;
                  return InkWell(
                    onTap: () => setState(() => _reasonIdx = i),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                const SizedBox(height: 10),
                Text('Catatan untuk Calon Relawan (Opsional)',
                    style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Tulis pesan suportif atau arahan tindak lanjut...',
                    hintStyle: raFont(11, FontWeight.w400, DesignTokens.textSecondary),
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
                      if (_reasonIdx == 3 &&
                          !FormValidator.validate(context, [
                            FormValidator.requiredText(_noteCtrl.text, 'Catatan penolakan', minLength: 10),
                          ])) {
                        return;
                      }
                      if (regId.isNotEmpty) {
                        final reason = _noteCtrl.text.trim().isNotEmpty
                            ? _noteCtrl.text.trim()
                            : _reasons[_reasonIdx];
                        await BackendService.updateVolunteerStatus(
                          regId: regId,
                          status: 'ditolak',
                          reason: reason,
                        );
                      }
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DesignTokens.error,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text('✕ Ya, Tolak Relawan',
                        style: raFont(13, FontWeight.w700, Colors.white)),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Kembali / Batal',
                        style: raFont(12.5, FontWeight.w600, DesignTokens.textPrimary)),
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
