/// <code-connect file="Figma" node-id="2601-529" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  int _selectedTab = 0; // 0: Donasi, 1: Volunteer
  int _selectedSdg = 0;
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  final _sdgFilters = const [
    'Semua',
    'SDG 1: Tanpa Kemiskinan',
    'SDG 13: Aksi Iklim',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool get _matchesDonation {
    if (_selectedSdg == 2) return false;
    if (_searchQuery.isEmpty) return true;
    const text = 'bantu paket sembako keluarga prasejahtera pesisir yayasan lentera asa';
    return text.contains(_searchQuery.toLowerCase());
  }

  bool get _matchesVolunteer {
    if (_selectedSdg == 1) return false;
    if (_searchQuery.isEmpty) return true;
    const text = 'aksi tanam 1.000 mangrove bersih pantai muara komunitas hijau lestari';
    return text.contains(_searchQuery.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final showDonation = _matchesDonation && (_selectedTab == 0 || _selectedSdg != 0 || _searchQuery.isNotEmpty);
    final showVolunteer = _matchesVolunteer && (_selectedTab == 1 || _selectedSdg == 0 || _selectedSdg == 2);

    return Scaffold(
      backgroundColor: DesignTokens.background,
      bottomNavigationBar: const RuangAksiBottomNav(currentIndex: 0),
      body: SafeArea(
        child: SingleChildScrollView(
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
                _buildUrgentDonationCard(context),
              ],
              if (showVolunteer) ...[
                const SizedBox(height: 20),
                _buildSectionHeader('Aksi Relawan Mendatang', 'Segera', const Color(0xFFD97706)),
                const SizedBox(height: 10),
                _buildUpcomingVolunteerCard(context),
              ],
              if (!showDonation && !showVolunteer) ...[
                const SizedBox(height: 20),
                _buildInteractiveStatusHeader(),
                const SizedBox(height: 10),
                _buildEmptyStateCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Halo, Nadya 👋',
                  style: raFont(18, FontWeight.w700, DesignTokens.textPrimary)),
              const SizedBox(height: 2),
              Text('Mari berbuat baik hari ini',
                  style: raFont(12, FontWeight.w400, DesignTokens.textSecondary)),
            ],
          ),
        ),
        Container(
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
            onTap: () => setState(() => _selectedSdg = i),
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
        Text('Lihat Semua', style: raFont(12, FontWeight.w600, const Color(0xFF356A3D))),
      ],
    );
  }

  Widget _buildUrgentDonationCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed('/detail-kampanye-donasi'),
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
                        _imgBadge('SDG 1', const Color(0xFF1E242B)),
                        const SizedBox(width: 6),
                        _imgBadge('Tersisa 14 Hari', const Color(0xFF356A3D)),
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
                    'Bantu Paket Sembako Keluarga Prasejahtera Pesisir',
                    style: raFont(14, FontWeight.w700, DesignTokens.textPrimary, height: 1.3),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text('Yayasan Lentera Asa',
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
                              text: 'Rp 3.500.000',
                              style: raFont(13, FontWeight.w700, const Color(0xFF356A3D)),
                            ),
                            TextSpan(
                              text: ' / Rp 10jt',
                              style: raFont(11, FontWeight.w400, DesignTokens.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Text('35% • 14 hari lagi',
                          style: raFont(11, FontWeight.w600, DesignTokens.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: const LinearProgressIndicator(
                      value: 0.35,
                      minHeight: 6,
                      backgroundColor: Color(0xFFE5E7EB),
                      color: Color(0xFF356A3D),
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

  Widget _buildUpcomingVolunteerCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed('/detail-kegiatan-volunteer'),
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
                      _imgBadge('SDG 13 & 15', const Color(0xFF1E242B)),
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
                  'Aksi Tanam 1.000 Mangrove & Bersih Pantai Muara',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary, height: 1.3),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text('Komunitas Hijau Lestari',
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
                    Text('Sabtu, 28 Mar 2026 • 07:30 WIB',
                        style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 13, color: DesignTokens.textSecondary),
                    const SizedBox(width: 6),
                    Text('Hutan Mangrove Ecomarine, Jakarta Utara',
                        style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Kuota Terisi 15 dari 30 relawan',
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

  Widget _buildInteractiveStatusHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Status Interaktif',
            style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
        Text('Preview UI State',
            style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
      ],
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
