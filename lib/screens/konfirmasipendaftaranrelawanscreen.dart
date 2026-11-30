/// <code-connect file="Figma" node-id="2601-2419" />
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../widgets/ruang_aksi_components.dart';

class KonfirmasiPendaftaranRelawanScreen extends StatelessWidget {
  const KonfirmasiPendaftaranRelawanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> reg = args is Map<String, dynamic>
        ? args
        : (DemoSession.localRegistrations.isNotEmpty
            ? DemoSession.localRegistrations.first
            : {});

    final regId = (reg['reg_id'] ?? '-').toString();
    final title = (reg['title'] ?? 'Kegiatan Volunteer').toString();
    final organizer = (reg['organizer'] ?? '-').toString();
    final division = (reg['divisi_pilihan'] ?? reg['division'] ?? '-').toString();
    final schedule = (reg['schedule'] ?? '-').toString();
    final location = (reg['location'] ?? '-').toString();
    final phone = (reg['no_wa'] ?? DemoSession.current.phone).toString();

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Konfirmasi Pendaftaran'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF3),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFB7E4C7), width: 2),
              ),
              child: const Icon(Icons.check_rounded, size: 34, color: Color(0xFF356A3D)),
            ),
            const SizedBox(height: 14),
            Text('Pendaftaran Terkirim!',
                style: raFont(18, FontWeight.w700, DesignTokens.textPrimary)),
            const SizedBox(height: 6),
            Text(
              'Terima kasih atas kepedulianmu. Koordinator kegiatan sedang meninjau data pendaftaran dan ketersediaan kuota divisimu.',
              textAlign: TextAlign.center,
              style: raFont(12, FontWeight.w400, DesignTokens.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2FE),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text('• MENUNGGU KONFIRMASI',
                  style: raFont(10.5, FontWeight.w700, const Color(0xFF0369A1))),
            ),
            const SizedBox(height: 16),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(regId,
                            overflow: TextOverflow.ellipsis,
                            style: raFont(12, FontWeight.w700, DesignTokens.textSecondary)),
                      ),
                      InkWell(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: regId));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Kode pendaftaran disalin')),
                          );
                        },
                        child: Text('Salin',
                            style: raFont(11.5, FontWeight.w700, const Color(0xFF356A3D))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(title,
                      style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
                  Text(organizer,
                      style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary)),
                  const Divider(height: 20),
                  _detailRow('Divisi Terpilih', division),
                  const SizedBox(height: 8),
                  _detailRow('Jadwal Aksi', schedule),
                  const SizedBox(height: 8),
                  _detailRow('Lokasi', location),
                  const SizedBox(height: 8),
                  _detailRow('Kontak Relawan', '${DemoSession.current.name} ($phone)'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Keamanan Komunitas & Privasi Grup',
                      style: raFont(12.5, FontWeight.w700, const Color(0xFF92400E))),
                  const SizedBox(height: 4),
                  Text(
                    'Tautan grup WhatsApp koordinasi lapangan akan muncul otomatis setelah pendaftaranmu diterima oleh koordinator komunitas.',
                    style: raFont(11.5, FontWeight.w400, const Color(0xFF92400E), height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context)
                    .pushReplacementNamed('/aksi-saya-tab-volunteer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF356A3D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Lihat Aksi Saya →',
                    style: raFont(13.5, FontWeight.w600, Colors.white)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.of(context).pushReplacementNamed('/beranda'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFDDE3EC)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Kembali ke Beranda',
                    style: raFont(13, FontWeight.w600, DesignTokens.textPrimary)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String val) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(val,
              textAlign: TextAlign.right,
              style: raFont(11.5, FontWeight.w700, DesignTokens.textPrimary)),
        ),
      ],
    );
  }
}
