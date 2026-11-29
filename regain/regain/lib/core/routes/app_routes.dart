import 'package:flutter/material.dart';

import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/reset_password_screen.dart';
import '../../features/auth/screens/sign_up_screen.dart';
import '../../features/auth/screens/verify_code_screen.dart';
import '../../features/map/screens/drop_off_points_screen.dart';
import '../../features/onboarding/screens/onboarding_one_screen.dart';
import '../../features/onboarding/screens/onboarding_three_screen.dart';
import '../../features/onboarding/screens/onboarding_two_screen.dart';
import '../../features/onboarding/screens/splash_screen.dart';
import '../../features/onboarding/screens/auth_choice_screen.dart';
import '../../features/map/screens/environmental_impact_screen.dart';
import '../../features/map/screens/green_hub_details_screen.dart';
import '../../features/scan/screens/item_details_screen.dart';
import '../../features/scan/screens/scan_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../widgets/main_shell.dart';
import '../widgets/placeholder_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const onboardingOne = '/onboarding-1';
  static const onboardingTwo = '/onboarding-2';
  static const onboardingThree = '/onboarding-3';

  static const signUp = '/sign-up';
  static const login = '/login';
  static const forgotPassword = '/forgot-password';
  static const verifyCode = '/verify-code';
  static const resetPassword = '/reset-password';
  static const authChoice = '/auth-choice';

  static const shell = '/shell';

  static const searchResults = '/search-results';
  static const scan = '/scan';
  static const itemDetails = '/item-details';

  static const scannedBatch = '/scanned-batch';
  static const addedToCollection = '/added-to-collection';
  static const thankYou = '/thank-you';
  static const collectionsHistory = '/collections-history';

  static const dropOffPoints = '/drop-off-points';
  static const greenHubDetails = '/green-hub-details';
  static const environmentalImpact = '/environmental-impact';

  static const editProfile = '/edit-profile';
  static const changePassword = '/change-password';

  static Widget _emailRoute(
    BuildContext context,
    Widget Function(String email) builder,
  ) {
    final email = ModalRoute.of(context)?.settings.arguments;
    if (email is! String || email.trim().isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('An email address is required to continue.'),
        ),
      );
    }
    return builder(email);
  }

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashScreen(),
        onboardingOne: (_) => const OnboardingOneScreen(),
        onboardingTwo: (_) => const OnboardingTwoScreen(),
        onboardingThree: (_) => const OnboardingThreeScreen(),
        signUp: (_) => const SignUpScreen(),
        login: (_) => const LoginScreen(),
        forgotPassword: (_) => const ForgotPasswordScreen(),
        verifyCode: (context) => _emailRoute(
              context,
              (email) => VerifyCodeScreen(email: email),
            ),
        resetPassword: (context) => _emailRoute(
              context,
              (email) => ResetPasswordScreen(email: email),
            ),
        authChoice: (_) => const AuthChoiceScreen(),
        shell: (_) => const MainShell(),
        searchResults: (_) => const PlaceholderScreen('Search Results'),
        scan: (_) => const ScanScreen(),
        itemDetails: (_) => const ItemDetailsScreen(),
        scannedBatch: (_) => const PlaceholderScreen('Scanned Batch'),
        addedToCollection: (_) =>
            const PlaceholderScreen('Added To Collection'),
        thankYou: (_) => const PlaceholderScreen('Thank You'),
        collectionsHistory: (_) =>
            const PlaceholderScreen('Collections History'),
        dropOffPoints: (_) => const DropOffPointsScreen(),
        greenHubDetails: (_) => const GreenHubDetailsScreen(),
        environmentalImpact: (_) => const EnvironmentalImpactScreen(),
        editProfile: (_) => const EditProfileScreen(),
        changePassword: (_) => const PlaceholderScreen('Change Password'),
      };
}
