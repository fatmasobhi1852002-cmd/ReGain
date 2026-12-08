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

  Future<void> _recordDropOff(
    CollectionProvider collection,
    String accountId,
    List<CollectionEntry> pending,
  ) async {
    final selected = <CollectionEntry>{...pending};
    final batch = await showDialog<List<CollectionEntry>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Record a drop-off'),
          content: SizedBox(
            width: 320,
            child: ListView(
              shrinkWrap: true,
              children: [
                const Text(
                    'Select the items you dropped off during this visit.'),
                for (final entry in pending)
                  CheckboxListTile(
                    title: Text(entry.item.name),
                    subtitle: Text(MaterialLocalizations.of(context)
                        .formatShortDate(entry.createdAt)),
                    value: selected.contains(entry),
                    onChanged: (checked) => setDialogState(() {
                      if (checked == true) {
                        selected.add(entry);
                      } else {
                        selected.remove(entry);
                      }
                    }),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: selected.isEmpty
                  ? null
                  : () => Navigator.pop(dialogContext, selected.toList()),
              child: const Text('Record'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || batch == null || collectionAccountId != accountId) return;
    try {
      await collection.recordDropOff(accountId, batch);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Could not record this drop-off. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final collection = context.watch<CollectionProvider>();
    final accountId = collectionAccountId;
    final pending = collection.pendingFor(accountId);
    final entries = collection
        .entriesFor(accountId)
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
              subtitle: Text(
                  '${entries.where((entry) => !collection.isDroppedOff(entry)).length} items awaiting drop-off'),
            ),
          ),
          if (accountId.isNotEmpty && pending.isNotEmpty)
            FilledButton(
              onPressed: collection.isRecording(accountId)
                  ? null
                  : () => _recordDropOff(collection, accountId, pending),
              child: Text(collection.isRecording(accountId)
                  ? 'Recording…'
                  : 'Record a drop-off'),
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
                subtitle: Text(collection.isDroppedOff(entry)
                    ? 'Drop-off recorded'
                    : MaterialLocalizations.of(context)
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
