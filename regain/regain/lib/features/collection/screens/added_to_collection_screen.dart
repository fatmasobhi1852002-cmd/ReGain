import 'package:flutter/material.dart';

import '../../../core/navigation/app_tab_navigation.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../provider/collection_provider.dart';

class AddedToCollectionScreen extends StatelessWidget {
  const AddedToCollectionScreen({super.key, required this.entry});

  final CollectionEntry entry;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Collection')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const CircleAvatar(
              radius: 38,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.check, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 18),
            Text('Added to Collection!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text(
                'Your item is recorded. Points are pending drop-off verification.',
                textAlign: TextAlign.center),
            const SizedBox(height: 22),
            Card(
              elevation: 0,
              color: Colors.white,
              child: Column(
                children: [
                  ListTile(
                    leading:
                        const Icon(Icons.recycling, color: AppColors.primary),
                    title: Text(entry.item.name),
                    subtitle: Text(entry.item.plasticType),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Estimated Value'),
                    trailing: Text('+${entry.item.greenPoints} Green Points'),
                  ),
                  ListTile(
                    title: const Text('Carbon Offset'),
                    trailing: Text('${entry.item.co2Offset} kg CO₂'),
                  ),
                  ListTile(
                    title: const Text('Date'),
                    trailing: Text(MaterialLocalizations.of(context)
                        .formatMediumDate(entry.createdAt)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                AppRoutes.collectionsHistory,
              ),
              child: const Text('View My Collections'),
            ),
            TextButton(
              onPressed: () => selectAppTab(context, 0),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      );
}
