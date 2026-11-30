/// <code-connect file="Figma" node-id="2601-5600" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../widgets/ruang_aksi_components.dart';

class BuatPengajuanAksiModalAsistensiGeminiAiScreen extends StatefulWidget {
  const BuatPengajuanAksiModalAsistensiGeminiAiScreen({super.key});

  @override
  State<BuatPengajuanAksiModalAsistensiGeminiAiScreen> createState() =>
      _BuatPengajuanAksiModalAsistensiGeminiAiScreenState();
}

class _BuatPengajuanAksiModalAsistensiGeminiAiScreenState
    extends State<BuatPengajuanAksiModalAsistensiGeminiAiScreen> {
  final _keywordsCtrl = TextEditingController();
  final _draftCtrl = TextEditingController();
  int _variantIndex = 0;
  bool _isGenerating = false;

  Future<void> _regenerateDraft() async {
    if (_isGenerating) return;
    final kw = _keywordsCtrl.text.trim();
    if (kw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi kata kunci aksi terlebih dahulu')),
      );
      return;
    }
    setState(() => _isGenerating = true);
    final aiDraft = await BackendService.generateProposalDraft(kw);
    final variants = [
      'Melalui program "$kw", kami mengajak masyarakat dan relawan untuk berkolaborasi langsung memberi dampak nyata dan berkelanjutan bagi lingkungan serta warga sekitar.',
      'Mari ambil bagian dalam gerakan sosial: $kw. Setiap dukungan Anda akan dikelola secara transparan dan disalurkan langsung kepada penerima manfaat bersama tim relawan di lapangan.',
      'Bersama RuangAksi, inisiatif "$kw" hadir untuk menjawab kebutuhan mendesak masyarakat. Seluruh proses pelaksanaan disertai laporan dampak terverifikasi.',
    ];
    if (!mounted) return;
    setState(() {
      _isGenerating = false;
      if (aiDraft != null) {
        _draftCtrl.text = aiDraft;
      } else {
        _variantIndex = (_variantIndex + 1) % variants.length;
        _draftCtrl.text = variants[_variantIndex];
      }
    });
  }

  @override
  void dispose() {
    _keywordsCtrl.dispose();
    _draftCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4B5563),
      appBar: const RuangAksiAppBar(title: 'Buat Pengajuan'),
      body: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: Color(0xFFD97706)),
                        const SizedBox(width: 8),
                        Text('Gemini AI Generator Deskripsi',
                            style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Text(
                  'Bantu buat draf proposal aksi sosial yang menggugah, terstruktur, dan siap kurasi dalam hitungan detik.',
                  style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
                ),
                const SizedBox(height: 14),
                Text('Poin Singkat / Kata Kunci Aksi',
                    style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _keywordsCtrl,
                  maxLines: 3,
                  style: raFont(12, FontWeight.w500, DesignTokens.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Contoh: pembagian sembako keluarga prasejahtera, lokasi, kebutuhan dana/relawan...',
                    hintStyle: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
                    filled: true,
                    fillColor: DesignTokens.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: _isGenerating ? null : _regenerateDraft,
                    icon: _isGenerating
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.auto_awesome, size: 16),
                    label: Text(_isGenerating ? 'Menyusun Draf...' : 'Buat Draf Deskripsi',
                        style: raFont(13, FontWeight.w700, Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF356A3D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6FBF8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFC7E2D2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Draf Rekomendasi Gemini AI (Dapat Diedit)',
                          style: raFont(11.5, FontWeight.w700, const Color(0xFF356A3D))),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _draftCtrl,
                        maxLines: 5,
                        style: raFont(12, FontWeight.w400, DesignTokens.textPrimary),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text('Saran SDG: SDG 1 (Tanpa Kemiskinan), SDG 12 (Konsumsi Bertanggung Jawab), SDG 17 (Kemitraan)',
                    style: raFont(11, FontWeight.w600, const Color(0xFFB45309))),
                const SizedBox(height: 14),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _isGenerating ? null : _regenerateDraft,
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Buat Ulang'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.of(context).pop(_draftCtrl.text),
                          icon: const Icon(Icons.check, size: 16),
                          label: Text('Gunakan Draf Ini',
                              style: raFont(13, FontWeight.w700, Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF356A3D),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
