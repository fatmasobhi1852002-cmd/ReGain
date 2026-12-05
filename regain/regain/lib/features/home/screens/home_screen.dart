import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/nav_provider.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../map/screens/recycling_map_screen.dart';
import '../data/home_mock_data.dart';
import '../models/drop_off_point.dart';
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
        final account = snapshot.data ?? FirebaseAuth.instance.currentUser;
        final displayName = account?.displayName?.trim();
        final emailName = account?.email?.split('@').first;
        final userName = displayName != null && displayName.isNotEmpty
            ? displayName
            : emailName != null && emailName.isNotEmpty
                ? emailName
                : 'Recycler';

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
                  onSubmitted: (query) => Navigator.pushNamed(
                    context,
                    AppRoutes.searchResults,
                    arguments: query.trim(),
                  ),
                  onFilterTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.searchResults,
                  ),
                ),
                const SizedBox(height: 16),
                DailyPerkCard(
                  onScanTap: () => Navigator.pushNamed(context, AppRoutes.scan),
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
                _nearby(context, account),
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

  Widget _nearby(BuildContext context, User? account) {
    final site = cairoRecyclingPoints[1];
    final profile = account == null
        ? null
        : FirebaseFirestore.instance.collection('users').doc(account.uid);
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: profile?.snapshots(),
      builder: (context, snapshot) {
        final saved = snapshot.data?.data()?['savedLocations'];
        final bookmarked = saved is List && saved.contains(site.name);
        return NearbySection(
          point: DropOffPoint(
            name: site.name,
            imagePath: 'assets/images/green_hub.png',
            illustrativePhoto: true,
            materials: [
              for (final material in site.materials)
                MaterialTag(material, AppColors.primary),
            ],
          ),
          onMapViewTap: () => context.read<NavProvider>().setIndex(1),
          onDirectionsTap: () => Navigator.pushNamed(
            context,
            AppRoutes.dropOffPoints,
            arguments: site,
          ),
          bookmarked: bookmarked,
          onBookmarkTap: profile == null
              ? null
              : () async {
                  try {
                    await profile.set({
                      'savedLocations': bookmarked
                          ? FieldValue.arrayRemove([site.name])
                          : FieldValue.arrayUnion([site.name]),
                    }, SetOptions(merge: true));
                  } on FirebaseException {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Could not update saved locations.')),
                      );
                    }
                  }
                },
        );
      },
    );
  }
}
