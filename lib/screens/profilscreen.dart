/// <code-connect file="Figma" node-id="2601-3905" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../widgets/profil_shared.dart';
import '../widgets/ruang_aksi_components.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> with RouteAware {
  int _statusTab = 0;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) appRouteObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _refreshData();
  }

  Future<void> _refreshData() async {
    await Future.wait([
      BackendService.fetchUserCommunity(),
      BackendService.fetchDonations(),
      BackendService.fetchVolunteerRegistrations(),
    ]);
    if (mounted) {
      setState(() {
        final st = DemoSession.myCommunity?['status_verifikasi']?.toString();
        if (st == 'pending') {
          _statusTab = 1;
        } else if (st == 'verified') {
          _statusTab = 2;
        } else if (st == 'rejected') {
          _statusTab = 3;
        } else {
          _statusTab = 0;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      bottomNavigationBar: const RuangAksiBottomNav(currentIndex: 2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            const Icon(Icons.person_outline, size: 20, color: Color(0xFF356A3D)),
            const SizedBox(width: 8),
            Text('Profil', style: raFont(16, FontWeight.w700, DesignTokens.textPrimary)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _showSettingsSheet(context),
            icon: const Icon(Icons.settings_outlined, color: DesignTokens.textPrimary),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: const Color(0xFF356A3D),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              ProfileUserCard(
                onEdit: () async {
                  await Navigator.of(context).pushNamed('/edit-profil-lengkap');
                  if (mounted) setState(() {});
                },
              ),
              const SizedBox(height: 14),
              _buildCommunityStatusCard(context),
              const SizedBox(height: 14),
              const ProfilePreferencesSection(),
              const SizedBox(height: 16),
              Text('RuangAksi Indonesia • v2.4.0',
                  style: raFont(11, FontWeight.w600, DesignTokens.textSecondary)),
              Text('Wadah Aksi Relawan & Kebaikan Terverifikasi',
                  style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Pengaturan Akun',
                style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: Color(0xFF356A3D)),
              title: Text('Edit Profil Lengkap',
                  style: raFont(13.5, FontWeight.w600, DesignTokens.textPrimary)),
              onTap: () async {
                Navigator.of(ctx).pop();
                await Navigator.of(context).pushNamed('/edit-profil-lengkap');
                if (mounted) setState(() {});
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline, color: Color(0xFF356A3D)),
              title: Text('Tentang RuangAksi',
                  style: raFont(13.5, FontWeight.w600, DesignTokens.textPrimary)),
              subtitle: Text('Versi 2.4.0 • Platform Aksi Sosial',
                  style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary)),
              onTap: () {
                Navigator.of(ctx).pop();
                showAboutDialog(
                  context: context,
                  applicationName: 'RuangAksi',
                  applicationVersion: 'v2.4.0',
                  children: const [
                    Text(
                      'Platform kolaborasi donasi dan relawan terverifikasi berbasis SDGs di Indonesia.',
                    ),
                  ],
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: Text('Keluar ke Halaman Login',
                  style: raFont(13.5, FontWeight.w600, Colors.redAccent)),
              onTap: () async {
                Navigator.of(ctx).pop();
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
      ),
    );
  }

  Widget _buildCommunityStatusCard(BuildContext context) {
    final tabs = const ['Belum Ada', 'Menunggu', 'Terverifikasi', 'Perbaikan'];
    final comm = DemoSession.myCommunity;
    final commStatus = comm?['status_verifikasi']?.toString() ?? 'none';

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Status Komunitas',
              style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
          Text('Kelola atau ajukan penggalangan dana & open recruitment relawan',
              style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(tabs.length, (i) {
                final active = _statusTab == i;
                return GestureDetector(
                  onTap: () => setState(() => _statusTab = i),
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFF356A3D) : DesignTokens.background,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      tabs[i],
                      style: raFont(11, FontWeight.w600,
                          active ? Colors.white : DesignTokens.textSecondary),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 14),
          _buildCommunityStatusContent(context, comm, commStatus),
        ],
      ),
    );
  }

  Widget _buildCommunityStatusContent(
      BuildContext context, Map<String, dynamic>? comm, String commStatus) {
    if (_statusTab == 1) {
      if (comm != null && commStatus == 'pending') {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (comm['nama_komunitas'] ?? comm['name'] ?? 'Komunitas').toString(),
                style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                'Pengajuan komunitas sedang ditinjau oleh tim kurator RuangAksi.',
                style: raFont(11.5, FontWeight.w500, const Color(0xFF92400E)),
              ),
            ],
          ),
        );
      }
      return _emptyCommunityState('Belum ada pengajuan komunitas yang menunggu verifikasi.');
    }

    if (_statusTab == 2) {
      if (comm != null && commStatus == 'verified') {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (comm['nama_komunitas'] ?? comm['name'] ?? 'Komunitas').toString(),
                style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                '${comm['kategori'] ?? ''} • ${comm['alamat_posko'] ?? comm['loc'] ?? ''}',
                style: raFont(11, FontWeight.w500, DesignTokens.textSecondary),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context)
                      .pushNamed('/profil-komunitas-terverifikasi'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF356A3D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text('Kelola Komunitas Saya →',
                      style: raFont(12.5, FontWeight.w700, Colors.white)),
                ),
              ),
            ],
          ),
        );
      }
      return _emptyCommunityState('Komunitasmu belum berstatus terverifikasi.');
    }

    if (_statusTab == 3) {
      if (comm != null && commStatus == 'rejected') {
        final note = comm['catatan_revisi']?.toString() ?? 'Silakan perbaiki berkas pendaftaran Anda.';
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (comm['nama_komunitas'] ?? comm['name'] ?? 'Komunitas').toString(),
                style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary),
              ),
              const SizedBox(height: 4),
              Text('Catatan Kurator: $note',
                  style: raFont(11.5, FontWeight.w500, DesignTokens.error)),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context)
                      .pushNamed('/daftarkan-komunitas-langkah1-profil'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF356A3D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Ajukan Ulang Komunitas'),
                ),
              ),
            ],
          ),
        );
      }
      return _emptyCommunityState('Tidak ada pengajuan komunitas yang memerlukan perbaikan.');
    }

    if (comm != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: DesignTokens.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              (comm['nama_komunitas'] ?? comm['name'] ?? 'Komunitas Terdaftar').toString(),
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              'Status verifikasi: ${commStatus == 'verified' ? 'Terverifikasi' : (commStatus == 'rejected' ? 'Perlu Perbaikan' : 'Menunggu Kurasi')}',
              style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context)
                    .pushNamed('/profil-komunitas-terverifikasi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF356A3D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Buka Halaman Komunitas'),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DesignTokens.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text('Ingin Menggerakkan Aksi Sosial?',
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 4),
          Text(
            'Daftarkan organisasimu untuk menggalang donasi dana, menyalurkan bantuan logistik, dan merekrut relawan berdedikasi secara transparan.',
            textAlign: TextAlign.center,
            style: raFont(11, FontWeight.w400, DesignTokens.textSecondary),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context)
                  .pushNamed('/daftarkan-komunitas-langkah1-profil'),
              icon: const Icon(Icons.add_circle_outline, size: 17),
              label: Text('Daftarkan Komunitas',
                  style: raFont(13, FontWeight.w700, Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCommunityState(String msg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DesignTokens.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        msg,
        textAlign: TextAlign.center,
        style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary),
      ),
    );
  }
}
