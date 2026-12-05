import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';

import '../widgets/onboarding_template.dart';

class OnboardingThreeScreen extends StatelessWidget {
  const OnboardingThreeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingTemplate(
      pageIndex: 2,
      icon: Icons.public_rounded,
      title: 'Together for\na Greener Tomorrow',
      subtitle:
          'Small actions create big changes. Build a cleaner, healthier planet together.',
      onNext: () => Navigator.pushNamedAndRemoveUntil(
          context, AppRoutes.login, (_) => false),
    );
  }
}
