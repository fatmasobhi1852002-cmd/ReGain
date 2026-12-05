import 'package:flutter/material.dart';
import '../../../core/widgets/app_logo.dart';

import '../../../core/navigation/app_tab_navigation.dart';
import '../../../core/theme/app_colors.dart';

class ThankYouScreen extends StatelessWidget {
  const ThankYouScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const AppBrand()),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 18),
            const CircleAvatar(
              radius: 46,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              child: Icon(Icons.eco, size: 42),
            ),
            const SizedBox(height: 28),
            Text(
              'Thank You!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 10),
            const Text(
              'You’re making a greener tomorrow!',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            const Card(
              elevation: 0,
              color: AppColors.primaryDark,
              child: ListTile(
                leading: Icon(Icons.recycling, color: Colors.white),
                title: Text('Your next drop-off',
                    style: TextStyle(color: Colors.white)),
                subtitle: Text(
                  'Green Points are awarded after your drop-off is verified.',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => selectAppTab(context, 0),
              child: const Text('Continue'),
            ),
          ],
        ),
      );
}
