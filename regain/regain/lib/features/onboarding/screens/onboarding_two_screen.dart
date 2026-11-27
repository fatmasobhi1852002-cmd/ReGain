import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../widgets/onboarding_template.dart';

class OnboardingTwoScreen extends StatelessWidget {
  const OnboardingTwoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingTemplate(
      pageIndex: 1,
      icon: Icons.card_giftcard_rounded,
      title: 'Earn Rewards\nMake a Difference',
      subtitle:
          'Recycle more, earn points, and enjoy rewards for every small step.',
      onNext: () => Navigator.pushNamed(context, AppRoutes.onboardingThree),
    );
  }
}
