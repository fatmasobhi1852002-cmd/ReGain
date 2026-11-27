import 'dart:async';
import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';

class SplashScreen
    extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() =>
      _SplashScreenState();
}

class _SplashScreenState
    extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(
        const Duration(
            milliseconds: 2800), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(
          context,
          AppRoutes.onboardingOne);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.splashStart,
              AppColors.splashEnd
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 3),
              Container(
                width: 120,
                height: 120,
                decoration:
                    BoxDecoration(
                  shape:
                      BoxShape.circle,
                  color: AppColors
                      .splashStart,
                  border: Border.all(
                      color: AppColors
                          .primaryLight,
                      width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors
                          .primaryLight
                          .withOpacity(
                              0.45),
                      blurRadius: 40,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const AppLogo(
                    size: 100,
                    borderRadius: 50),
              ),
              const SizedBox(
                  height: 28),
              const Text(
                'ReGain',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight:
                      FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'TURN WASTE INTO VALUE',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                      FontWeight.w700,
                  color: AppColors
                      .primaryLight,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(
                  height: 14),
              const Text(
                'Less Waste, More Value, A Greener\nTomorrow Together',
                textAlign:
                    TextAlign.center,
                style: TextStyle(
                    fontSize: 13,
                    color:
                        Colors.white70,
                    height: 1.5),
              ),
              const Spacer(flex: 3),
              Padding(
                padding:
                    const EdgeInsets
                        .symmetric(
                        horizontal: 90),
                child:
                    TweenAnimationBuilder<
                        double>(
                  tween: Tween(
                      begin: 0, end: 1),
                  duration:
                      const Duration(
                          milliseconds:
                              2500),
                  builder: (context,
                          value, _) =>
                      ClipRRect(
                    borderRadius:
                        BorderRadius
                            .circular(
                                8),
                    child:
                        LinearProgressIndicator(
                      value: value,
                      minHeight: 4,
                      backgroundColor:
                          Colors
                              .white12,
                      valueColor:
                          const AlwaysStoppedAnimation(
                              AppColors
                                  .primaryLight),
                    ),
                  ),
                ),
              ),
              const SizedBox(
                  height: 16),
              const Text(
                'V2.4.0  \u2022  ECO-INTELLIGENCE',
                style: TextStyle(
                    fontSize: 11,
                    color:
                        Colors.white38,
                    letterSpacing: 1.5),
              ),
              const SizedBox(
                  height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
