import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/nav_provider.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../data/home_mock_data.dart';
import '../presentation/widgets/categories_section.dart';
import '../presentation/widgets/daily_perk_card.dart';
import '../presentation/widgets/diverted_summary_card.dart';
import '../presentation/widgets/eco_tip_card.dart';
import '../presentation/widgets/greeting_row.dart';
import '../presentation/widgets/home_top_bar.dart';
import '../presentation/widgets/nearby_section.dart';
import '../presentation/widgets/search_field.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final account = snapshot.data;
        final displayName = account?.displayName?.trim();
        final emailName = account?.email?.split('@').first;
        final userName = displayName != null && displayName.isNotEmpty
            ? displayName
            : emailName != null && emailName.isNotEmpty
                ? emailName
                : HomeMockData.userName;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                HomeTopBar(
                  onAvatarTap: () => context.read<NavProvider>().setIndex(3),
                ),
                const SizedBox(height: 12),
                GreetingRow(
                  userName: userName,
                  streakDays: HomeMockData.streakDays,
                ),
                const SizedBox(height: 16),
                SearchField(
                  onFilterTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.searchResults,
                  ),
                ),
                const SizedBox(height: 16),
                DailyPerkCard(
                  onScanTap: () =>
                      Navigator.pushNamed(context, AppRoutes.scan),
                ),
                const SizedBox(height: 24),
                CategoriesSection(
                  categories: HomeMockData.categories,
                  onViewAllTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.searchResults,
                  ),
                  onCategoryTap: (category) => Navigator.pushNamed(
                    context,
                    AppRoutes.searchResults,
                    arguments: category.name,
                  ),
                ),
                const SizedBox(height: 16),
                DivertedSummaryCard(
                  divertedKg: HomeMockData.divertedKg,
                  co2SavedKg: HomeMockData.co2SavedKg,
                  onHistoryTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.collectionsHistory,
                  ),
                ),
                const SizedBox(height: 24),
                NearbySection(
                  point: HomeMockData.nearbyPoint,
                  onMapViewTap: () => context.read<NavProvider>().setIndex(1),
                  onDirectionsTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.dropOffPoints,
                  ),
                ),
                const SizedBox(height: 16),
                const EcoTipCard(
                  title: 'Rinse Before You Drop',
                  message: 'Clean plastics yield 15% higher recycling purity.',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
