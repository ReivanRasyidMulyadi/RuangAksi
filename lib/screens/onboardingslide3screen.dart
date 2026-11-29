/// <code-connect file="Figma" node-id="2601-9" />
import 'package:flutter/material.dart';
import '../widgets/onboarding_template.dart';

class OnboardingSlide3Screen extends StatelessWidget {
  const OnboardingSlide3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingTemplate(
      activeIndex: 2,
      showBackArrow: true,
      title: 'Aman, Terverifikasi, & Transparan',
      description:
          'Setiap komunitas telah diverifikasi identitasnya dan rutin membagikan laporan penyaluran bantuan.',
      ctaLabel: 'Mulai',
      onNext: () =>
          Navigator.of(context).pushReplacementNamed('/autentikasi-masuk-akun'),
      illustration: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFD9F2E2).withOpacity(0.8),
                    const Color(0xFFEAF0FA).withOpacity(0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Container(
              width: 112,
              height: 132,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _bar(16, const Color(0xFFDDE3EC)),
                      const SizedBox(width: 6),
                      _bar(28, const Color(0xFF8CC797)),
                      const SizedBox(width: 6),
                      _bar(38, const Color(0xFF356A3D)),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    height: 8,
                    width: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 8,
                    width: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 22,
              child: Container(
                width: 78,
                height: 88,
                decoration: BoxDecoration(
                  color: const Color(0xFF356A3D),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.check_rounded, size: 40, color: Colors.white),
              ),
            ),
            Positioned(
              left: 20,
              bottom: 36,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x18000000),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.volunteer_activism,
                    size: 22, color: Color(0xFFD97706)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(double height, Color color) {
    return Container(
      width: 12,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
