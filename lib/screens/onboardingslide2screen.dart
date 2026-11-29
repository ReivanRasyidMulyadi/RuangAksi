/// <code-connect file="Figma" node-id="2601-70" />
import 'package:flutter/material.dart';
import '../widgets/onboarding_template.dart';

class OnboardingSlide2Screen extends StatelessWidget {
  const OnboardingSlide2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingTemplate(
      activeIndex: 1,
      title: 'Jadi Relawan Tanpa Ribet',
      description:
          'Temukan kegiatan sosial di sekitarmu, pilih peranmu, dan terhubung langsung dengan komunitas.',
      ctaLabel: 'Lanjut',
      onNext: () => Navigator.of(context).pushNamed('/onboarding-slide3'),
      footerText: 'Kembali ke pengenalan',
      onFooterTap: () => Navigator.of(context).pop(),
      illustration: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF3F7FA), Color(0xFFFCF4EB)],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              left: 14,
              top: 14,
              child: OnboardingChip(
                icon: Icons.eco_rounded,
                iconColor: Color(0xFF356A3D),
                label: 'Tanam Pohon',
              ),
            ),
            const Positioned(
              right: 14,
              top: 22,
              child: OnboardingChip(
                icon: Icons.groups_rounded,
                iconColor: Color(0xFFD97706),
                label: 'Bakti Sosial',
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 14,
              child: Center(
                child: OnboardingChip(
                  icon: Icons.location_on_outlined,
                  iconColor: Color(0xFF5E6672),
                  label: 'Jakarta & sekitarnya',
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on, size: 30, color: Color(0xFF7A4B2A)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _volunteerAvatar(const Color(0xFF356A3D), Icons.eco),
                      const SizedBox(width: 12),
                      const Icon(Icons.park_rounded, size: 32, color: Color(0xFF4C9A5A)),
                      const SizedBox(width: 12),
                      _volunteerAvatar(const Color(0xFFE07A5F), Icons.medical_services_outlined),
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

  Widget _volunteerAvatar(Color shirtColor, IconData badgeIcon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(
            color: Color(0xFFF4C7A1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.face, size: 18, color: Color(0xFF3F2E21)),
        ),
        const SizedBox(height: 4),
        Container(
          width: 44,
          height: 48,
          decoration: BoxDecoration(
            color: shirtColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(badgeIcon, size: 20, color: Colors.white),
        ),
      ],
    );
  }
}
