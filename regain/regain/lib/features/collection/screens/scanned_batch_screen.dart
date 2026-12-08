import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../provider/collection_provider.dart';

class ScannedBatchScreen extends StatelessWidget {
  const ScannedBatchScreen({super.key, required this.entry});

  final CollectionEntry entry;

  @override
  Widget build(BuildContext context) {
    final item = entry.item;
    final droppedOff = context.watch<CollectionProvider>().isDroppedOff(entry);
    return Scaffold(
      appBar: AppBar(title: const Text('Item Details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Scanned Batch',
              style: TextStyle(color: AppColors.primary)),
          const SizedBox(height: 10),
          if (item.resinCode == '01')
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset('assets/images/pet_bottle.png',
                  height: 210, fit: BoxFit.cover),
            ),
          Card(
            color: Colors.white,
            elevation: 0,
            child: Column(
              children: [
                ListTile(
                  title: Text(item.name),
                  subtitle: Text(item.plasticType),
                  trailing:
                      const Icon(Icons.recycling, color: AppColors.primary),
                ),
                ListTile(
                  title: const Text('Estimated Reward'),
                  trailing: Text('+${item.greenPoints} Green Points'),
                ),
                ListTile(
                  title: const Text('Estimated Ecological Impact'),
                  subtitle: Text('${item.co2Offset} kg CO₂'),
                ),
                ListTile(
                  leading: const Icon(Icons.pending_actions),
                  title: Text(
                      droppedOff ? 'Drop-off recorded' : 'Awaiting drop-off'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.dropOffPoints),
            child: const Text('View Drop-off Location'),
          ),
        ],
      ),
    );
  }
}
