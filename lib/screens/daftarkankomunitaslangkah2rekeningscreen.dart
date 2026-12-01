/// <code-connect file="Figma" node-id="2601-4292" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/local_db_service.dart';
import '../widgets/ruang_aksi_components.dart';

class DaftarkanKomunitasLangkah2RekeningScreen extends StatefulWidget {
  const DaftarkanKomunitasLangkah2RekeningScreen({super.key});

  @override
  State<DaftarkanKomunitasLangkah2RekeningScreen> createState() =>
      _DaftarkanKomunitasLangkah2RekeningScreenState();
}

class _DaftarkanKomunitasLangkah2RekeningScreenState
    extends State<DaftarkanKomunitasLangkah2RekeningScreen> {
  String _bank = 'Bank Central Asia (BCA)';
  final _rekCtrl = TextEditingController();
  final _ownerCtrl = TextEditingController();
  final _branchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final saved = await LocalDbService.getDraft('community_step2');
    final draft = saved ?? DemoSession.communityDraft;
    if (draft.isEmpty || !mounted) return;
    setState(() {
      final b = (draft['bankName'] ?? '').toString();
      if (const [
        'Bank Central Asia (BCA)',
        'Bank Mandiri',
        'Bank Rakyat Indonesia (BRI)',
        'Bank Syariah Indonesia (BSI)',
      ].contains(b)) {
        _bank = b;
      }
      _rekCtrl.text = (draft['bankAccount'] ?? '').toString();
      _ownerCtrl.text = (draft['bankOwner'] ?? '').toString();
      _branchCtrl.text = (draft['bankBranch'] ?? '').toString();
    });
  }

  Future<void> _persistDraft() async {
    DemoSession.communityDraft['bankName'] = _bank;
    DemoSession.communityDraft['bankAccount'] = _rekCtrl.text.trim();
    DemoSession.communityDraft['bankOwner'] = _ownerCtrl.text.trim();
    DemoSession.communityDraft['bankBranch'] = _branchCtrl.text.trim();
    await LocalDbService.saveDraft('community_step2', {
      'bankName': _bank,
      'bankAccount': _rekCtrl.text.trim(),
      'bankOwner': _ownerCtrl.text.trim(),
      'bankBranch': _branchCtrl.text.trim(),
    });
  }

  @override
  void dispose() {
    _rekCtrl.dispose();
    _ownerCtrl.dispose();
    _branchCtrl.dispose();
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
          child: Row(
            children: [
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('← Kembali',
                    style: raFont(13, FontWeight.w600, DesignTokens.textPrimary)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!FormValidator.validate(context, [
                        FormValidator.requiredText(_bank, 'Nama bank'),
                        FormValidator.digitsOnlyMin(_rekCtrl.text, 8, 'Nomor rekening'),
                        FormValidator.requiredText(_ownerCtrl.text, 'Nama pemilik rekening', minLength: 3),
                        FormValidator.requiredText(_branchCtrl.text, 'Kantor cabang', minLength: 3),
                      ])) {
                        return;
                      }
                      await _persistDraft();
                      if (context.mounted) {
                        Navigator.of(context).pushNamed(
                            '/daftarkan-komunitas-langkah3-verifikasi-identitas');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF356A3D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Lanjut ke Identitas →',
                        style: raFont(13.5, FontWeight.w700, Colors.white)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const CommunityStepperHeader(activeStep: 2),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Rekening ini digunakan untuk penyaluran donasi kampanye. Nama pemilik wajib sama dengan identitas penanggung jawab di langkah berikutnya.',
                      style: raFont(11.5, FontWeight.w500, const Color(0xFF92400E)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pilih Bank / E-Wallet',
                            style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _bank,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: DesignTokens.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: const [
                            'Bank Central Asia (BCA)',
                            'Bank Mandiri',
                            'Bank Rakyat Indonesia (BRI)',
                            'Bank Syariah Indonesia (BSI)',
                          ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _bank = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        _field('Nomor Rekening / Virtual Account', _rekCtrl),
                        const SizedBox(height: 12),
                        _field('Nama Pemilik Rekening (Terverifikasi)', _ownerCtrl),
                        const SizedBox(height: 12),
                        _field('Kantor Cabang Pembuka', _branchCtrl),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Kurator dan bukti transfer donasi akan otomatis meneruskan dana ke rekening ini secara transparan.',
                            style: raFont(11, FontWeight.w500, const Color(0xFF1E4632)),
                          ),
                        ),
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

  Widget _field(String label, TextEditingController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl,
          style: raFont(12.5, FontWeight.w600, DesignTokens.textPrimary),
          decoration: InputDecoration(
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
