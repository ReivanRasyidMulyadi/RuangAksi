import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/backend_service.dart';
import 'ruang_aksi_components.dart';

class ProfileUserCard extends StatelessWidget {
  final String? location;
  final String? bio;
  final List<String> tags;
  final List<Widget> roleBadges;
  final VoidCallback onEdit;

  const ProfileUserCard({
    super.key,
    this.location,
    this.bio,
    this.tags = const [],
    this.roleBadges = const [],
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final user = DemoSession.current;
    final effectiveLocation =
        (location != null && location!.trim().isNotEmpty)
            ? location!.trim()
            : user.domicile.trim();
    final effectiveBio =
        (bio != null && bio!.trim().isNotEmpty) ? bio!.trim() : user.bio.trim();
    final effectiveTags = tags.isNotEmpty ? tags : user.interests;
    final hasPhone = user.phone.trim().isNotEmpty && user.phone.trim() != '-';

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFFECFDF3),
                backgroundImage: DemoSession.avatarBytes != null
                    ? MemoryImage(DemoSession.avatarBytes!)
                    : null,
                child: DemoSession.avatarBytes == null
                    ? Text(
                        DemoSession.initials,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF356A3D),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: raFont(15, FontWeight.w700, DesignTokens.textPrimary),
                          ),
                        ),
                        if (user.uid.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.verified, size: 15, color: Color(0xFF0284C7)),
                        ],
                      ],
                    ),
                    Text(
                      user.email,
                      style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
                    ),
                    if (hasPhone)
                      Text(
                        user.phone,
                        style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
                      ),
                    if (effectiveLocation.isNotEmpty)
                      Text(
                        effectiveLocation,
                        style: raFont(11, FontWeight.w500, const Color(0xFF356A3D)),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (roleBadges.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: roleBadges),
          ],
          if (effectiveBio.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              effectiveBio,
              style: raFont(12, FontWeight.w400, DesignTokens.textSecondary, height: 1.4),
            ),
          ],
          if (effectiveTags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: effectiveTags
                  .map((t) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF3),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          t,
                          style: raFont(10.5, FontWeight.w600, const Color(0xFF356A3D)),
                        ),
                      ))
                  .toList(),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _stat('${DemoSession.localRegistrations.length}', 'Aksi Diikuti'),
                _divider(),
                _stat(_formatDonationTotal(), 'Donasi (Rp)'),
                _divider(),
                _stat('${_acceptedVolunteerCount()}', 'Diterima'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: Text(
                'Edit Profil Lengkap',
                style: raFont(12.5, FontWeight.w600, DesignTokens.textPrimary),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: DesignTokens.textPrimary,
                side: const BorderSide(color: Color(0xFFDDE3EC)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _acceptedVolunteerCount() {
    return DemoSession.localRegistrations
        .where((r) => (r['status_pendaftaran'] ?? r['status']) == 'diterima')
        .length;
  }

  String _formatDonationTotal() {
    final total = DemoSession.localDonations.fold<int>(
      0,
      (sum, d) => sum + ((d['nominal'] ?? d['amount'] ?? 0) as num).toInt(),
    );
    if (total >= 1000000) return '${(total / 1000000).toStringAsFixed(1)}Jt';
    if (total >= 1000) return '${(total / 1000).round()}K';
    return '$total';
  }

  Widget _stat(String val, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(val, style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
          Text(label, style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 28, color: const Color(0xFFE2E8F0));
}

class ProfilePreferencesSection extends StatelessWidget {
  final bool includeCommunitySettings;

  const ProfilePreferencesSection({super.key, this.includeCommunitySettings = false});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: Text(
              includeCommunitySettings ? 'PENGATURAN AKUN & LEMBAGA' : 'PREFERENSI & AKUN',
              style: raFont(10.5, FontWeight.w700, DesignTokens.textSecondary),
            ),
          ),
          if (includeCommunitySettings) ...[
            _menuTile(
              Icons.account_balance_outlined,
              'Pengaturan Komunitas & Legalitas',
              'Kelola aksi, rekening lembaga, dan kurasi',
              () => Navigator.of(context).pushNamed('/kelola-komunitas-saya-tampilan-rapi'),
            ),
            const Divider(height: 1),
          ],
          _menuTile(
            Icons.lock_outline_rounded,
            'Pengaturan Akun & Keamanan',
            'PIN, Kata Sandi, 2-Factor',
            () => _showSecuritySheet(context),
          ),
          const Divider(height: 1),
          _menuTile(
            Icons.receipt_long_outlined,
            'Riwayat Transaksi & Kwitansi Pajak',
            'Bukti donasi digital resmi',
            () => _showReceiptsSheet(context),
          ),
          const Divider(height: 1),
          _menuTile(
            Icons.help_outline_rounded,
            'Pusat Bantuan & Tanya RuangAksi',
            'FAQ & Layanan Bantuan Pengguna',
            () => _showHelpCenterSheet(context),
          ),
          const Divider(height: 1),
          _menuTile(
            Icons.description_outlined,
            'Syarat, Ketentuan & Privasi',
            'Pedoman integritas komunitas',
            () => _showTermsPrivacySheet(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: DesignTokens.error, size: 20),
            title: Text(
              'Keluar dari Akun',
              style: raFont(13, FontWeight.w600, DesignTokens.error),
            ),
            trailing: const Icon(Icons.chevron_right, size: 18, color: DesignTokens.error),
            onTap: () async {
              await BackendService.signOut();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/autentikasi-masuk-akun',
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _menuTile(IconData icon, String title, String sub, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, size: 20, color: DesignTokens.textPrimary),
      title: Text(title, style: raFont(13, FontWeight.w600, DesignTokens.textPrimary)),
      subtitle: Text(sub, style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
      trailing: const Icon(Icons.chevron_right, size: 18, color: DesignTokens.textSecondary),
      onTap: onTap,
    );
  }

  void _showSecuritySheet(BuildContext context) async {
    final settings = await BackendService.getSecuritySettings();
    if (!context.mounted) return;
    final pinCtrl = TextEditingController();
    bool twoFactor = settings['twoFactor'] == true;
    final bool hasPin = settings['hasPin'] == true;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pengaturan Akun & Keamanan',
                  style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
              const SizedBox(height: 4),
              Text('Akun aktif: ${DemoSession.current.email}',
                  style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary)),
              const SizedBox(height: 14),
              TextField(
                controller: pinCtrl,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: hasPin
                      ? 'Ubah PIN Keamanan (6 digit)'
                      : 'Atur PIN Keamanan (6 digit)',
                  filled: true,
                  fillColor: DesignTokens.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Verifikasi 2 Langkah (2FA)',
                    style: raFont(13, FontWeight.w600, DesignTokens.textPrimary)),
                subtitle: Text('Konfirmasi keamanan tambahan pada akun',
                    style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
                value: twoFactor,
                activeColor: const Color(0xFF356A3D),
                onChanged: (v) async {
                  setModalState(() => twoFactor = v);
                  await BackendService.saveSecuritySettings(twoFactor: v);
                },
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final ok = await BackendService.resetPassword(
                            DemoSession.current.email);
                        if (ctx.mounted) {
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(ok
                                  ? 'Link reset sandi dikirim ke ${DemoSession.current.email}'
                                  : 'Reset sandi tidak tersedia. Pastikan Anda login dengan email terdaftar.'),
                            ),
                          );
                        }
                      },
                      child: const Text('Reset Sandi'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!FormValidator.validate(ctx, [
                          FormValidator.digitsOnlyMin(pinCtrl.text, 6, 'PIN Keamanan'),
                        ])) {
                          return;
                        }
                        await BackendService.saveSecuritySettings(
                          pin: pinCtrl.text.trim(),
                          twoFactor: twoFactor,
                        );
                        if (ctx.mounted) {
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Pengaturan keamanan & PIN berhasil disimpan!'),
                              backgroundColor: Color(0xFF356A3D),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF356A3D),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Simpan PIN'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReceiptsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: BackendService.fetchDonations(),
          builder: (ctx, snap) {
            final items = snap.data ?? DemoSession.localDonations;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Riwayat Transaksi & Kwitansi Pajak',
                    style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
                const SizedBox(height: 10),
                if (snap.connectionState == ConnectionState.waiting && items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (items.isEmpty)
                  Text('Belum ada transaksi donasi tercatat.',
                      style: raFont(12, FontWeight.w400, DesignTokens.textSecondary))
                else
                  ...items.take(3).map((d) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.receipt_long_rounded,
                            color: Color(0xFF356A3D)),
                        title: Text(
                          (d['judul_kampanye'] ?? d['title'] ?? 'Donasi').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: raFont(12.5, FontWeight.w600, DesignTokens.textPrimary),
                        ),
                        subtitle: Text(
                          'Ref: ${d['donation_id'] ?? d['ref'] ?? '-'} • ${d['status_transaksi'] ?? d['status'] ?? 'menunggu_konfirmasi'}',
                          style: raFont(11, FontWeight.w400, DesignTokens.textSecondary),
                        ),
                      )),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      pushTabReplacement(context, '/aksi-saya-tab-donasi');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF356A3D),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Lihat Semua di Aksi Saya'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showHelpCenterSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pusat Bantuan & Tanya RuangAksi',
                style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
            const SizedBox(height: 10),
            _faqItem('Bagaimana cara verifikasi donasi?',
                'Unggah bukti transfer pada halaman Donasi Dana; kurator memvalidasi maksimal 1x24 jam.'),
            _faqItem('Bagaimana mendaftarkan komunitas?',
                'Buka menu Profil → Daftarkan Komunitas, lalu lengkapi profil, rekening, dan dokumen KYC.'),
            _faqItem('Apakah donasi mendapatkan E-Kwitansi?',
                'Ya, E-Kwitansi resmi tersedia otomatis di tab Aksi Saya setelah donasi tercatat.'),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final uri = Uri.parse(
                      'mailto:support@ruangaksi.id?subject=Bantuan%20Aplikasi%20RuangAksi');
                  final launched = await launchUrl(uri);
                  if (!launched && ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('Hubungi kami melalui email: support@ruangaksi.id')),
                    );
                  }
                },
                icon: const Icon(Icons.mail_outline, size: 17),
                label: const Text('Hubungi Dukungan (support@ruangaksi.id)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF356A3D),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _faqItem(String q, String a) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q, style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 2),
          Text(a, style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary)),
        ],
      ),
    );
  }

  void _showTermsPrivacySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Syarat, Ketentuan & Privasi',
                style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
            const SizedBox(height: 10),
            Text(
              '1. Integritas & Transparansi: Setiap penggalangan dana dan kegiatan relawan wajib menyertakan laporan penyaluran yang dapat diaudit publik.\n'
              '2. Perlindungan Data Pribadi: Data KTP, nomor WhatsApp, dan bukti transaksi hanya digunakan untuk verifikasi internal RuangAksi.\n'
              '3. Larangan Penyalahgunaan: Akun atau komunitas yang terbukti memanipulasi laporan akan dinonaktifkan permanen.',
              style: raFont(12, FontWeight.w400, DesignTokens.textPrimary, height: 1.45),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF356A3D),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Saya Mengerti'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
