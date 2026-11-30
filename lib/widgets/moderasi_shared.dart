import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import 'ruang_aksi_components.dart';

class ModerasiHeader extends StatelessWidget {
  final int activeTab; // 0: Komunitas, 1: Aksi, 2: Donasi Dana
  final String title;

  const ModerasiHeader({
    super.key,
    required this.activeTab,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset('assets/images/logo_ruangaksi.png', width: 26, height: 26),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('RuangAksi', style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
                Text('Dashboard Moderasi',
                    style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
              ],
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('Admin / Kurator',
                  style: raFont(10, FontWeight.w700, const Color(0xFF356A3D))),
            ),
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Keluar',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              icon: const Icon(Icons.logout_rounded, size: 19, color: DesignTokens.error),
              onPressed: () async {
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
        const SizedBox(height: 14),
        Text(title, style: raFont(17, FontWeight.w700, DesignTokens.textPrimary)),
        const SizedBox(height: 10),
        Row(
          children: [
            _statCard('${DemoSession.moderationCommunities.length}', 'Komunitas\npending'),
            const SizedBox(width: 8),
            _statCard('${DemoSession.moderationActions.length}', 'Aksi pending\nmenunggu kurasi'),
            const SizedBox(width: 8),
            _statCard('${DemoSession.moderationDonations.length}', 'Bukti donasi\nmenunggu validasi'),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF1F4),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _tab(context, 0, 'Komunitas (${DemoSession.moderationCommunities.length})',
                  '/dashboard-moderasi-tab-komunitas'),
              _tab(context, 1, 'Aksi (${DemoSession.moderationActions.length})',
                  '/dashboard-moderasi-tab-aksi'),
              _tab(context, 2, 'Donasi (${DemoSession.moderationDonations.length})',
                  '/dashboard-moderasi-tab-donasi-dana'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statCard(String val, String label) {
    return Expanded(
      child: SectionCard(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(val, style: raFont(17, FontWeight.w700, DesignTokens.textPrimary)),
            Text(label,
                maxLines: 2,
                style: raFont(9.5, FontWeight.w500, DesignTokens.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int idx, String label, String route) {
    final active = activeTab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (!active) pushTabReplacement(context, route);
        },
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            color: active ? const Color(0xFF356A3D) : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: raFont(
              10.5,
              FontWeight.w700,
              active ? Colors.white : DesignTokens.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
