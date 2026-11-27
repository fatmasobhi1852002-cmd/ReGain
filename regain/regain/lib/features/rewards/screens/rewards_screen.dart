import 'package:flutter/material.dart';

import '../../../core/data/mock_data.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = MockData.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Rewards'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: AppColors.primary,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.stars_rounded,
                      color: Colors.white, size: 44),
                  const SizedBox(height: 8),
                  Text(
                    '${user.points} points',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Keep recycling to earn more rewards',
                    style: TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Your level',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.workspace_premium,
                  color: AppColors.accent, size: 32),
              title: Text('Level ${user.level} · ${user.levelTitle}'),
              subtitle: Text('${user.itemsRecycled} items recycled'),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Ways to earn',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.qr_code_scanner, color: AppColors.primary),
              title: Text('Scan recyclable items'),
              subtitle: Text('Earn points every time you recycle.'),
              onTap: () => Navigator.pushNamed(context, AppRoutes.scan),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.location_on, color: AppColors.primary),
              title: Text('Visit a drop-off point'),
              subtitle: Text('Find a nearby recycling hub.'),
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.dropOffPoints,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
