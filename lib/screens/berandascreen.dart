/// <code-connect file="Figma" node-id="2601-529" />
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/backend_service.dart';
import '../widgets/ruang_aksi_components.dart';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> with RouteAware {
  int _selectedTab = 0; // 0: Donasi, 1: Volunteer
  int _selectedSdg = 0;
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  List<Map<String, dynamic>> _campaigns = BackendService.defaultCampaigns;

  final _sdgFilters = const [
    'Semua',
    'SDG 1: Tanpa Kemiskinan',
    'SDG 12: Konsumsi & Produksi',
    'SDG 17: Kemitraan',
  ];

  @override
  void initState() {
    super.initState();
    _loadPrefsAndCampaigns();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) appRouteObserver.subscribe(this, route);
  }

  @override
  void didPopNext() {
    _loadCampaigns();
  }

  Future<void> _loadPrefsAndCampaigns() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedSdg = prefs.getInt('beranda_selected_sdg') ?? 0;
      if (mounted && savedSdg < _sdgFilters.length) {
        setState(() => _selectedSdg = savedSdg);
      }
    } catch (_) {}
    await _loadCampaigns();
  }

  Future<void> _saveSdgPref(int idx) async {
    setState(() => _selectedSdg = idx);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('beranda_selected_sdg', idx);
    } catch (_) {}
  }

  Future<void> _loadCampaigns() async {
    final rows = await BackendService.fetchCampaigns();
    if (mounted) {
      setState(() => _campaigns = rows);
    }
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesFilter(Map<String, dynamic> c) {
    final tags = (c['sdg_tags'] ?? c['kategori_sdg'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    if (_selectedSdg == 1 && !tags.any((t) => t.contains('SDG 1') && !t.contains('12') && !t.contains('17'))) {
      return false;
    }
    if (_selectedSdg == 2 && !tags.any((t) => t.contains('SDG 12'))) return false;
    if (_selectedSdg == 3 && !tags.any((t) => t.contains('SDG 17'))) return false;
    if (_searchQuery.isEmpty) return true;
    final haystack =
        '${c['judul_lower'] ?? c['title'] ?? c['judul'] ?? ''} ${c['organizer'] ?? c['nama_komunitas'] ?? ''} ${c['location'] ?? c['lokasi_kegiatan'] ?? ''}'
            .toLowerCase();
    return haystack.contains(_searchQuery.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final donationList = _campaigns
        .where((c) => (c['type'] == 'donation' || c['tipe_aksi'] == 'donasi') && _matchesFilter(c))
        .toList();
    final volunteerList = _campaigns
        .where((c) => (c['type'] == 'volunteer' || c['tipe_aksi'] == 'volunteer') && _matchesFilter(c))
        .toList();
    final showDonation = donationList.isNotEmpty &&
        (_selectedTab == 0 || _selectedSdg != 0 || _searchQuery.isNotEmpty);
    final showVolunteer = volunteerList.isNotEmpty &&
        (_selectedTab == 1 || _selectedSdg == 0 || _selectedSdg >= 2);

    return Scaffold(
      backgroundColor: DesignTokens.background,
      bottomNavigationBar: const RuangAksiBottomNav(currentIndex: 0),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadCampaigns,
          color: const Color(0xFF356A3D),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGreetingHeader(),
                const SizedBox(height: 14),
                _buildSearchBar(),
                const SizedBox(height: 12),
                _buildCategoryToggle(),
                const SizedBox(height: 12),
                _buildSdgChips(),
                if (showDonation) ...[
                  const SizedBox(height: 20),
                  _buildSectionHeader('Aksi Donasi Mendesak', 'Prioritas', const Color(0xFFDC2626)),
                  const SizedBox(height: 10),
                  ...donationList.map((c) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildUrgentDonationCard(context, c),
                      )),
                ],
                if (showVolunteer) ...[
                  const SizedBox(height: 20),
                  _buildSectionHeader('Aksi Relawan Mendatang', 'Segera', const Color(0xFFD97706)),
                  const SizedBox(height: 10),
                  ...volunteerList.map((c) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildUpcomingVolunteerCard(context, c),
                      )),
                ],
                if (!showDonation && !showVolunteer) ...[
                  const SizedBox(height: 20),
                  _buildEmptyStateCard(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingHeader() {
    final firstName = DemoSession.current.name.split(' ').first;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Halo, $firstName 👋',
                  style: raFont(18, FontWeight.w700, DesignTokens.textPrimary)),
              const SizedBox(height: 2),
              Text('Mari berbuat baik hari ini',
                  style: raFont(12, FontWeight.w400, DesignTokens.textSecondary)),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => showNotificationsSheet(context),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFEAECEF)),
            ),
            child: const Icon(Icons.notifications_none_rounded,
                size: 20, color: DesignTokens.textPrimary),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEAECEF)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 18, color: DesignTokens.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v.trim()),
              style: raFont(13, FontWeight.w500, DesignTokens.textPrimary),
              decoration: InputDecoration(
                hintText: 'Cari aksi sosial...',
                hintStyle: raFont(13, FontWeight.w400, DesignTokens.textSecondary),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (_searchQuery.isNotEmpty)
            GestureDetector(
              onTap: () => setState(() {
                _searchCtrl.clear();
                _searchQuery = '';
              }),
              child: const Icon(Icons.close, size: 16, color: DesignTokens.textSecondary),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF1F4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _toggleItem(0, Icons.volunteer_activism_outlined, 'Donasi'),
          _toggleItem(1, Icons.groups_outlined, 'Volunteer'),
        ],
      ),
    );
  }

  Widget _toggleItem(int index, IconData icon, String label) {
    final active = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          height: 38,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: active
                ? const [BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 1))]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 16,
                  color: active ? const Color(0xFF356A3D) : DesignTokens.textSecondary),
              const SizedBox(width: 6),
              Text(
                label,
                style: raFont(13, FontWeight.w600,
                    active ? const Color(0xFF356A3D) : DesignTokens.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSdgChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_sdgFilters.length, (i) {
          final active = _selectedSdg == i;
          return GestureDetector(
            onTap: () => _saveSdgPref(i),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: active ? const Color(0xFF356A3D) : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: active ? const Color(0xFF356A3D) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Text(
                _sdgFilters[i],
                style: raFont(
                  11,
                  FontWeight.w600,
                  active ? Colors.white : DesignTokens.textSecondary,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String badge, Color badgeColor) {
    return Row(
      children: [
        Text(title, style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: badgeColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(badge, style: raFont(10, FontWeight.w700, badgeColor)),
        ),
        const Spacer(),
        GestureDetector(
          onTap: () => _saveSdgPref(0),
          child: Text('Lihat Semua',
              style: raFont(12, FontWeight.w600, const Color(0xFF356A3D))),
        ),
      ],
    );
  }

  String _formatRupiah(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  Widget _buildUrgentDonationCard(BuildContext context, Map<String, dynamic> c) {
    final title = (c['title'] ?? c['judul'] ?? '-').toString();
    final organizer = (c['organizer'] ?? c['nama_komunitas'] ?? '-').toString();
    final tags = ((c['sdg_tags'] ?? c['kategori_sdg']) as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    final collected = ((c['collected_amount'] ?? c['dana_terkumpul']) as num?)?.toInt() ?? 0;
    final target = ((c['target_amount'] ?? c['target_dana']) as num?)?.toInt() ?? 0;
    final progress = target > 0 ? (collected / target).clamp(0.0, 1.0) : 0.0;
    final pct = (progress * 100).round();
    final eventDate = (c['event_date'] ?? c['tanggal_kegiatan'] ?? 'Aktif').toString();

    return GestureDetector(
      onTap: () {
        DemoSession.activeCampaign = c;
        Navigator.of(context).pushNamed('/detail-kampanye-donasi', arguments: c);
      },
      child: SectionCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 140,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF567D63), Color(0xFF2B4C38)],
                ),
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(Icons.volunteer_activism_rounded,
                        size: 48, color: Colors.white54),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Row(
                      children: [
                        _imgBadge(tags.join(' & '), const Color(0xFF1E242B)),
                        const SizedBox(width: 6),
                        _imgBadge('Tersisa $eventDate', const Color(0xFF356A3D)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: raFont(14, FontWeight.w700, DesignTokens.textPrimary, height: 1.3),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(organizer,
                          style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary)),
                      const SizedBox(width: 4),
                      const Icon(Icons.verified, size: 13, color: Color(0xFF0284C7)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: _formatRupiah(collected),
                              style: raFont(13, FontWeight.w700, const Color(0xFF356A3D)),
                            ),
                            TextSpan(
                              text: ' / ${_formatRupiah(target)}',
                              style: raFont(11, FontWeight.w400, DesignTokens.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Text('$pct% • $eventDate',
                          style: raFont(11, FontWeight.w600, DesignTokens.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: const Color(0xFFE5E7EB),
                      color: const Color(0xFF356A3D),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingVolunteerCard(BuildContext context, Map<String, dynamic> c) {
    final title = (c['title'] ?? c['judul'] ?? '-').toString();
    final organizer = (c['organizer'] ?? c['nama_komunitas'] ?? '-').toString();
    final tags = ((c['sdg_tags'] ?? c['kategori_sdg']) as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    final eventDate = (c['event_date'] ?? c['tanggal_kegiatan'] ?? 'Segera').toString();
    final location = (c['location'] ?? c['lokasi_kegiatan'] ?? '-').toString();
    final targetVol = ((c['target_volunteers'] ?? c['kuota_maksimal']) as num?)?.toInt() ?? 0;
    final regVol = ((c['registered_volunteers'] ?? c['jumlah_terdaftar']) as num?)?.toInt() ?? 0;

    return GestureDetector(
      onTap: () {
        DemoSession.activeCampaign = c;
        Navigator.of(context).pushNamed('/detail-kegiatan-volunteer', arguments: c);
      },
      child: SectionCard(
        padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 132,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3D7A5A), Color(0xFF1E4632)],
              ),
            ),
            child: Stack(
              children: [
                const Center(
                  child: Icon(Icons.park_rounded, size: 48, color: Colors.white54),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Row(
                    children: [
                      _imgBadge(tags.join(' & '), const Color(0xFF1E242B)),
                      const SizedBox(width: 6),
                      _imgBadge('Terverifikasi', const Color(0xFF356A3D)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary, height: 1.3),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(organizer,
                        style: raFont(11.5, FontWeight.w500, DesignTokens.textSecondary)),
                    const SizedBox(width: 4),
                    const Icon(Icons.verified, size: 13, color: Color(0xFF0284C7)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 13, color: DesignTokens.textSecondary),
                    const SizedBox(width: 6),
                    Text(eventDate,
                        style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 13, color: DesignTokens.textSecondary),
                    const SizedBox(width: 6),
                    Text(location,
                        style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Kuota Terisi $regVol dari $targetVol relawan',
                        style: raFont(11, FontWeight.w600, const Color(0xFF356A3D))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('CEPAT DAFTAR',
                          style: raFont(10, FontWeight.w700, const Color(0xFF356A3D))),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildEmptyStateCard() {
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFECFDF3),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.filter_list_off_rounded,
                size: 22, color: Color(0xFF356A3D)),
          ),
          const SizedBox(height: 10),
          Text('Belum ada aksi yang sesuai',
              style: raFont(13.5, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 4),
          Text(
            'Coba gunakan kata kunci lain atau ubah filter kategori SDG Anda.',
            textAlign: TextAlign.center,
            style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => setState(() {
              _selectedSdg = 0;
              _searchCtrl.clear();
              _searchQuery = '';
            }),
            icon: const Icon(Icons.refresh_rounded, size: 15),
            label: Text('Reset Filter', style: raFont(12, FontWeight.w600, Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF356A3D),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imgBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.85),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: raFont(10, FontWeight.w600, Colors.white)),
    );
  }
}
