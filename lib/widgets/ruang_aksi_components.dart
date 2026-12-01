import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';

final RouteObserver<ModalRoute<void>> appRouteObserver = RouteObserver<ModalRoute<void>>();

class PickedPhoto {
  final String name;
  final Uint8List bytes;
  const PickedPhoto({required this.name, required this.bytes});
}

Future<PickedPhoto?> pickPhotoFromGallery() async {
  final picker = ImagePicker();
  final file = await picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: 800,
    imageQuality: 75,
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  return PickedPhoto(name: file.name, bytes: bytes);
}

void pushTabReplacement(BuildContext context, String routeName) {
  final builder = _tabRouteRegistry[routeName];
  if (builder == null) {
    Navigator.of(context).pushReplacementNamed(routeName);
    return;
  }
  Navigator.of(context).pushReplacement(
    PageRouteBuilder(
      settings: RouteSettings(name: routeName),
      transitionDuration: const Duration(milliseconds: 160),
      reverseTransitionDuration: const Duration(milliseconds: 160),
      pageBuilder: (_, __, ___) => builder(context),
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        );
      },
    ),
  );
}

final Map<String, WidgetBuilder> _tabRouteRegistry = {};

void registerTabRoutes(Map<String, WidgetBuilder> routes) {
  _tabRouteRegistry.addAll(routes);
}

TextStyle raFont(double size, FontWeight weight, Color color,
    {double? height, double? letterSpacing}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

class SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color? borderColor;

  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? const Color(0xFFEAECEF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class RuangAksiAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;

  const RuangAksiAppBar({super.key, required this.title, this.actions});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: DesignTokens.textPrimary, size: 20),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      title: Text(
        title,
        style: raFont(15, FontWeight.w700, DesignTokens.textPrimary),
      ),
      actions: actions ??
          [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: Color(0xFF356A3D),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.verified_user_outlined,
                    color: Colors.white, size: 16),
              ),
            ),
          ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: const Color(0xFFECEFF3)),
      ),
    );
  }
}

class CampaignMiniCard extends StatelessWidget {
  final String badgeText;
  final String? title;
  final String? organizer;

  const CampaignMiniCard({
    super.key,
    this.badgeText = 'Aksi Sosial',
    this.title,
    this.organizer,
  });

  @override
  Widget build(BuildContext context) {
    final active = DemoSession.activeCampaign;
    final resolvedTitle = title ??
        (active?['title'] ?? active?['judul'] ?? 'Kampanye RuangAksi').toString();
    final resolvedOrg = organizer ??
        (active?['organizer'] ?? active?['nama_komunitas'] ?? '-').toString();

    return SectionCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: const LinearGradient(
                colors: [Color(0xFF4C7C59), Color(0xFF2B5237)],
              ),
            ),
            child: const Icon(Icons.volunteer_activism, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badgeText,
                    style: raFont(10, FontWeight.w600, const Color(0xFFB45309)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  resolvedTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: raFont(13, FontWeight.w700, DesignTokens.textPrimary),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      resolvedOrg,
                      style: raFont(11, FontWeight.w500, DesignTokens.textSecondary),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.verified, size: 13, color: Color(0xFF0284C7)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LogisticsSummaryCard extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>>? items;

  const LogisticsSummaryCard({
    super.key,
    this.title = 'Daftar Barang Diserahkan',
    this.items,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedItems = items ??
        (DemoSession.donationDraft['items'] as List?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList() ??
        [];

    return SectionCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
              Text('${resolvedItems.length} Jenis Item',
                  style: raFont(11, FontWeight.w600, const Color(0xFF356A3D))),
            ],
          ),
          const SizedBox(height: 10),
          if (resolvedItems.isEmpty)
            Text('Belum ada barang dipilih.',
                style: raFont(12, FontWeight.w400, DesignTokens.textSecondary))
          else
            ...resolvedItems.map((it) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _itemRow(
                    (it['name'] ?? '-').toString(),
                    '${it['qty'] ?? 1} ${it['unit'] ?? 'Unit'}',
                  ),
                )),
        ],
      ),
    );
  }

  Widget _itemRow(String name, String qty) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: DesignTokens.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.inventory_2_outlined, size: 16, color: Color(0xFF356A3D)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(name, style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text(qty, style: raFont(11, FontWeight.w700, DesignTokens.textPrimary)),
          ),
        ],
      ),
    );
  }
}

class StickyBottomBar extends StatelessWidget {
  final String topLabel;
  final String valueLabel;
  final String buttonText;
  final VoidCallback onPressed;

  const StickyBottomBar({
    super.key,
    required this.topLabel,
    required this.valueLabel,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFECEFF3))),
        boxShadow: [
          BoxShadow(color: Color(0x0D000000), blurRadius: 10, offset: Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(topLabel, style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                  const SizedBox(height: 2),
                  Text(valueLabel, style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(buttonText, style: raFont(13, FontWeight.w600, Colors.white)),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward, size: 16, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RuangAksiBottomNav extends StatelessWidget {
  final int currentIndex;

  const RuangAksiBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      backgroundColor: Colors.white,
      selectedItemColor: const Color(0xFF356A3D),
      unselectedItemColor: DesignTokens.textSecondary,
      selectedLabelStyle: raFont(11, FontWeight.w600, const Color(0xFF356A3D)),
      unselectedLabelStyle: raFont(11, FontWeight.w500, DesignTokens.textSecondary),
      type: BottomNavigationBarType.fixed,
      onTap: (idx) {
        if (idx == 0 && currentIndex != 0) {
          pushTabReplacement(context, '/beranda');
        } else if (idx == 1 && currentIndex != 1) {
          pushTabReplacement(context, '/aksi-saya-tab-donasi');
        } else if (idx == 2 && currentIndex != 2) {
          pushTabReplacement(context, '/profil');
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Beranda'),
        BottomNavigationBarItem(icon: Icon(Icons.volunteer_activism_outlined), label: 'Aksi Saya'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'Profil'),
      ],
    );
  }
}

class CommunityStepperHeader extends StatelessWidget {
  final int activeStep; // 1..4

  const CommunityStepperHeader({super.key, required this.activeStep});

  @override
  Widget build(BuildContext context) {
    final labels = const ['Profil', 'Rekening', 'Identitas', 'Tinjau'];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: List.generate(4, (i) {
          final step = i + 1;
          final done = step < activeStep;
          final current = step == activeStep;
          return Expanded(
            child: Row(
              children: [
                Column(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: (done || current)
                            ? const Color(0xFF356A3D)
                            : const Color(0xFFEFF1F4),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: done
                            ? const Icon(Icons.check, size: 15, color: Colors.white)
                            : Text(
                                '$step',
                                style: raFont(
                                  11.5,
                                  FontWeight.w700,
                                  current ? Colors.white : DesignTokens.textSecondary,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      labels[i],
                      style: raFont(
                        10,
                        current ? FontWeight.w700 : FontWeight.w500,
                        (done || current)
                            ? const Color(0xFF356A3D)
                            : DesignTokens.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (i < 3)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 16, left: 4, right: 4),
                      color: done ? const Color(0xFF356A3D) : const Color(0xFFE2E8F0),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class FormValidator {
  static String? requiredText(String value, String label, {int minLength = 1}) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '$label wajib diisi';
    if (trimmed.length < minLength) {
      return '$label minimal $minLength karakter';
    }
    return null;
  }

  static String? email(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Email wajib diisi';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
    return ok ? null : 'Format email tidak valid (contoh: nama@email.com)';
  }

  static String? whatsapp(String value, {String label = 'Nomor WhatsApp'}) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '$label wajib diisi';
    if (digits.length < 9 || digits.length > 15) {
      return '$label harus 9–15 digit angka';
    }
    return null;
  }

  static String? digitsOnlyMin(String value, int minLen, String label) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '$label wajib diisi';
    if (digits.length < minLen) {
      return '$label minimal $minLen digit angka';
    }
    return null;
  }

  static String? amountMin(String value, int minAmount, String label) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    final numVal = int.tryParse(digits) ?? 0;
    if (numVal < minAmount) {
      return '$label minimal Rp $minAmount';
    }
    return null;
  }

  static bool validate(BuildContext context, List<String?> checks) {
    for (final err in checks) {
      if (err != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(err)),
                ],
              ),
              backgroundColor: const Color(0xFFB91C1C),
              behavior: SnackBarBehavior.floating,
            ),
          );
        return false;
      }
    }
    return true;
  }
}

void showNotificationsSheet(BuildContext context) {
  final donations = DemoSession.localDonations;
  final regs = DemoSession.localRegistrations;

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
          Text('Notifikasi Terbaru',
              style: raFont(15, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 12),
          if (donations.isEmpty && regs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Belum ada aktivitas atau notifikasi baru.',
                style: raFont(12.5, FontWeight.w400, DesignTokens.textSecondary),
              ),
            )
          else ...[
            if (donations.isNotEmpty)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFECFDF3),
                  child: Icon(Icons.verified_outlined, color: Color(0xFF356A3D), size: 18),
                ),
                title: Text(
                  'Status Donasi: ${donations.first['judul_kampanye'] ?? donations.first['title'] ?? 'Donasi'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: raFont(13, FontWeight.w600, DesignTokens.textPrimary),
                ),
                subtitle: Text(
                  'Status: ${donations.first['status_transaksi'] ?? donations.first['status'] ?? 'menunggu_konfirmasi'}',
                  style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
                ),
              ),
            if (regs.isNotEmpty)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFEF3C7),
                  child: Icon(Icons.event_available_outlined, color: Color(0xFFD97706), size: 18),
                ),
                title: Text(
                  'Pendaftaran Relawan: ${regs.first['title'] ?? 'Kegiatan'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: raFont(13, FontWeight.w600, DesignTokens.textPrimary),
                ),
                subtitle: Text(
                  'Status: ${regs.first['status_pendaftaran'] ?? regs.first['status'] ?? 'menunggu_konfirmasi'}',
                  style: raFont(11.5, FontWeight.w400, DesignTokens.textSecondary),
                ),
              ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
              ),
              child: const Text('Tutup'),
            ),
          ),
        ],
      ),
    ),
  );
}

class AksiSayaHeaderActions extends StatelessWidget {
  const AksiSayaHeaderActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () => pushTabReplacement(context, '/beranda'),
          icon: const Icon(Icons.search, size: 20, color: DesignTokens.textPrimary),
          tooltip: 'Cari Aksi',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        ),
        const SizedBox(width: 4),
        IconButton(
          onPressed: () => showNotificationsSheet(context),
          icon: const Icon(Icons.notifications_none, size: 20, color: DesignTokens.textPrimary),
          tooltip: 'Notifikasi',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: () => pushTabReplacement(context, '/profil'),
          child: const CircleAvatar(
            radius: 15,
            backgroundColor: Color(0xFF356A3D),
            child: Icon(Icons.person, size: 16, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
