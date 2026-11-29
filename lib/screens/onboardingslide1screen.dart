/// <code-connect file="Figma" node-id="2601-197" />
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/onboarding_template.dart';

class OnboardingSlide1Screen extends StatelessWidget {
  const OnboardingSlide1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingTemplate(
      activeIndex: 0,
      title: 'Berbagi Kebaikan Lebih Mudah',
      description:
          'Salurkan donasi dana maupun barang layak pakai langsung ke komunitas sosial yang membutuhkan.',
      badgeText: 'Penyaluran 100% transparan & terverifikasi',
      ctaLabel: 'Lanjut',
      onNext: () => Navigator.of(context).pushNamed('/onboarding-slide2'),
      footerText: 'Terbuka untuk relawan & donatur seluruh Indonesia',
      illustration: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFDF3EA), Color(0xFFEAF5EE)],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              left: 14,
              top: 14,
              child: OnboardingChip(
                icon: Icons.monetization_on_rounded,
                iconColor: Color(0xFFD97706),
                label: 'Rp Donasi',
              ),
            ),
            const Positioned(
              right: 14,
              top: 22,
              child: OnboardingChip(
                icon: Icons.thumb_up_alt_rounded,
                iconColor: Color(0xFF0284C7),
                label: 'Aksi Nyata',
              ),
            ),
            const Positioned(
              right: 14,
              bottom: 14,
              child: OnboardingChip(
                icon: Icons.inventory_2_outlined,
                iconColor: Color(0xFF356A3D),
                label: 'Barang Layak',
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        margin: const EdgeInsets.only(bottom: 24, right: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE07A5F),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Center(
                          child: Text(
                            'Rp',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 84,
                            height: 76,
                            decoration: BoxDecoration(
                              color: const Color(0xFF356A3D),
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            bottom: 0,
                            child: Container(width: 14, color: const Color(0xFFE07A5F)),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            child: Container(height: 12, color: const Color(0xFFE07A5F)),
                          ),
                          Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.favorite,
                                size: 13, color: Color(0xFFE07A5F)),
                          ),
                        ],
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
}
