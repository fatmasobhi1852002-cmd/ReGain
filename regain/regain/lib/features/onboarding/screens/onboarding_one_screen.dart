import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../widgets/onboarding_template.dart';

class OnboardingOneScreen extends StatelessWidget {
  const OnboardingOneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingTemplate(
      pageIndex: 0,
      icon: Icons.eco_rounded,
      title: 'Turn Waste\nInto Value',
      subtitle:
          'Recycle your everyday waste, earn rewards, and make a cleaner, greener world.',
      onNext: () => Navigator.pushNamed(context, AppRoutes.onboardingTwo),
    );
  }
}
