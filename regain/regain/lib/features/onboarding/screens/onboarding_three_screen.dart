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
      title: 'Together for a\nGreener Tomorrow',
      subtitle: 'Join a community building a cleaner, more sustainable future.',
      isLast: true,
      onNext: () => Navigator.pushNamedAndRemoveUntil(
          context, AppRoutes.signUp, (route) => false),
    );
  }
}
