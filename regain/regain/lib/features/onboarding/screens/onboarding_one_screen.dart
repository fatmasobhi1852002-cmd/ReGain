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
          'Give everyday waste a second life by recycling it the right way.',
      onNext: () => Navigator.pushNamed(context, AppRoutes.onboardingTwo),
    );
  }
}
