import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../provider/collection_provider.dart';

String get collectionAccountId => FirebaseAuth.instance.currentUser?.uid ?? '';

class CollectionsHistoryScreen extends StatefulWidget {
  const CollectionsHistoryScreen({super.key});

  @override
  State<CollectionsHistoryScreen> createState() =>
      _CollectionsHistoryScreenState();
}

class _CollectionsHistoryScreenState extends State<CollectionsHistoryScreen> {
  bool _thisMonth = true;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final entries = context
        .watch<CollectionProvider>()
        .entriesFor(collectionAccountId)
        .where((entry) =>
            !_thisMonth ||
            (entry.createdAt.year == now.year &&
                entry.createdAt.month == now.month))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Collections History')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('This Month')),
              ButtonSegment(value: false, label: Text('All Time')),
            ],
            selected: {_thisMonth},
            onSelectionChanged: (value) =>
                setState(() => _thisMonth = value.single),
          ),
          const SizedBox(height: 16),
          Card(
            color: AppColors.tile,
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.eco, color: AppColors.primary),
              title: const Text('Activity Overview'),
              subtitle: Text('${entries.length} items awaiting drop-off'),
            ),
          ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            const Center(child: Text('Your scanned items will appear here.')),
          for (final entry in entries)
            Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                leading: const Icon(Icons.recycling, color: AppColors.primary),
                title: Text(entry.item.name),
                subtitle: Text(MaterialLocalizations.of(context)
                    .formatShortDate(entry.createdAt)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.scannedBatch,
                  arguments: entry,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
