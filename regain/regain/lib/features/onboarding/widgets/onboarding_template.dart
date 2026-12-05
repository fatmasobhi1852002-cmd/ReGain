import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_logo.dart';

class OnboardingTemplate extends StatelessWidget {
  const OnboardingTemplate({
    super.key,
    required this.pageIndex,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onNext,
    this.isLast = false,
  });

  final int pageIndex;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onNext;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    const images = ['one', 'two', 'three'];
    final lines = title.split('\n');
    return Scaffold(
      backgroundColor: const Color(0xFF073B31),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/intro-${images[pageIndex]}.png',
              fit: BoxFit.cover),
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context, AppRoutes.login, (_) => false),
                    child: const Text('Skip >'),
                  ),
                ),
                if (pageIndex == 0)
                  const AppLogo(size: 80, borderRadius: 18)
                else
                  const SizedBox(height: 35),
                const SizedBox(height: 12),
                for (final (index, line) in lines.indexed)
                  Text(line,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: index == 0
                            ? const Color(0xFF122F27)
                            : const Color(0xFF087442),
                        fontSize: 29,
                        height: 1.04,
                        fontWeight: FontWeight.w800,
                      )),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 290),
                  child: Text(subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF17372D))),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                      images.length,
                      (index) => Container(
                            width: 9,
                            height: 9,
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: index == pageIndex
                                  ? const Color(0xFF86DA85)
                                  : Colors.transparent,
                              border:
                                  Border.all(color: const Color(0xFFB9E7AE)),
                            ),
                          )),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 190,
                  child: FilledButton(
                    onPressed: onNext,
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF198344)),
                    child: const Text('Next  →'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
