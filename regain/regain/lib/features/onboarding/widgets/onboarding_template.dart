import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../provider/onboarding_provider.dart';

class OnboardingTemplate extends StatefulWidget {
  final int pageIndex;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onNext;
  final bool isLast;

  const OnboardingTemplate({
    super.key,
    required this.pageIndex,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onNext,
    this.isLast = false,
  });

  @override
  State<OnboardingTemplate> createState() => _OnboardingTemplateState();
}

class _OnboardingTemplateState extends State<OnboardingTemplate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<OnboardingProvider>().setPage(widget.pageIndex);
    });
  }

  void _skip() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.authChoice,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FFF9),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, Color(0xFFE7F7EA)],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: MediaQuery.sizeOf(context).height * 0.28,
            child: CustomPaint(
              painter: _OnboardingLandscapePainter(widget.pageIndex),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 8, 26, 14),
              child: Column(
                children: [
                  _topBar(),
                  Expanded(child: _illustration()),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.h1.copyWith(
                      fontSize: 27,
                      height: 1.14,
                      color: const Color(0xFF173B27),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      widget.subtitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: const Color(0xFF526B5B),
                        height: 1.45,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _dots(),
                  const SizedBox(height: 20),
                  _bottomAction(),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar() {
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          const Spacer(),
          TextButton(
            onPressed: _skip,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text(
              'Skip',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _illustration() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sceneSize = math.min(
          constraints.maxWidth * 0.92,
          constraints.maxHeight * 0.9,
        );
        final orbitSize = sceneSize * 0.86;
        final badgeSize = sceneSize * 0.2;

        return Center(
          child: SizedBox(
            width: sceneSize,
            height: sceneSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: orbitSize,
                  height: orbitSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFB7E5C3).withOpacity(0.35),
                  ),
                ),
                Container(
                  width: orbitSize * 0.72,
                  height: orbitSize * 0.72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFE1F4E5), Color(0xFFC5E9CE)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.1),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: orbitSize * 0.48,
                  height: orbitSize * 0.48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: const Color(0xFFD8EEDF),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.14),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    widget.icon,
                    size: orbitSize * 0.26,
                    color: AppColors.primary,
                  ),
                ),
                Positioned(
                  top: sceneSize * 0.13,
                  right: sceneSize * 0.08,
                  child: _floatingIcon(
                    Icons.eco_rounded,
                    badgeSize,
                    const Color(0xFFE2F5D8),
                    const Color(0xFF4A9A50),
                  ),
                ),
                Positioned(
                  bottom: sceneSize * 0.12,
                  left: sceneSize * 0.08,
                  child: _floatingIcon(
                    widget.pageIndex == 1
                        ? Icons.stars_rounded
                        : Icons.recycling_rounded,
                    badgeSize * 1.08,
                    const Color(0xFFFFF2CC),
                    const Color(0xFFE2A928),
                  ),
                ),
                Positioned(
                  bottom: sceneSize * 0.1,
                  right: sceneSize * 0.12,
                  child: _floatingIcon(
                    Icons.water_drop_rounded,
                    badgeSize * 0.74,
                    const Color(0xFFE1F3F4),
                    const Color(0xFF48A5A1),
                  ),
                ),
                Positioned(
                  top: sceneSize * 0.16,
                  left: sceneSize * 0.13,
                  child: Icon(
                    Icons.eco_rounded,
                    size: sceneSize * 0.09,
                    color: const Color(0xFF72B978),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _floatingIcon(
    IconData icon,
    double size,
    Color background,
    Color foreground,
  ) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.12),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.52, color: foreground),
    );
  }

  Widget _dots() {
    final current = context.watch<OnboardingProvider>().currentPage;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final active = index == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 22 : 7,
          height: 7,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : const Color(0xFFA8CBAE),
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }

  Widget _bottomAction() {
    return SizedBox(
      width: 190,
      height: 46,
      child: ElevatedButton(
        onPressed: widget.onNext,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryLight,
          foregroundColor: Colors.white,
          elevation: 3,
          shadowColor: AppColors.primary.withOpacity(0.25),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(widget.isLast ? 'Get Started' : 'Next'),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}

class _OnboardingLandscapePainter extends CustomPainter {
  final int pageIndex;

  const _OnboardingLandscapePainter(this.pageIndex);

  @override
  void paint(Canvas canvas, Size size) {
    final skylinePaint = Paint()
      ..color = const Color(0xFFB8DCC2).withOpacity(0.35);
    final buildingWidths = [
      0.07,
      0.1,
      0.065,
      0.12,
      0.08,
      0.1,
      0.065,
      0.11,
      0.08
    ];
    final buildingHeights = [
      0.35,
      0.53,
      0.42,
      0.62,
      0.4,
      0.55,
      0.34,
      0.49,
      0.38
    ];
    var x = 0.0;
    for (var index = 0; index < buildingWidths.length; index++) {
      final width = size.width * buildingWidths[index];
      final height = size.height * buildingHeights[index];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.height * 0.3 - height * 0.18, width, height),
          const Radius.circular(4),
        ),
        skylinePaint,
      );
      x += width + size.width * 0.025;
    }

    final backHill = Path()
      ..moveTo(0, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.32,
        size.width * 0.57,
        size.height * 0.62,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.83,
        size.width,
        size.height * 0.5,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      backHill,
      Paint()
        ..color =
            pageIndex == 2 ? const Color(0xFF9CCB9A) : const Color(0xFFAED6A9),
    );

    final frontHill = Path()
      ..moveTo(0, size.height * 0.76)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.48,
        size.width * 0.53,
        size.height * 0.76,
      )
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 1.02,
        size.width,
        size.height * 0.69,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontHill, Paint()..color = const Color(0xFF438B50));
  }

  @override
  bool shouldRepaint(covariant _OnboardingLandscapePainter oldDelegate) {
    return oldDelegate.pageIndex != pageIndex;
  }
}
