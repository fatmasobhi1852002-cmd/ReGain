import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../scan/models/scanned_item.dart';

class CollectionEntry {
  const CollectionEntry(this.item, this.createdAt);

  final ScannedItem item;
  final DateTime createdAt;
}

class CollectionProvider extends ChangeNotifier {
  final _entries = <String, List<CollectionEntry>>{};
  final _droppedOff = <CollectionEntry>{};
  final _recording = <String>{};

  List<CollectionEntry> entriesFor(String accountId) =>
      List.unmodifiable(_entries[accountId] ?? const <CollectionEntry>[]);

  bool isDroppedOff(CollectionEntry entry) => _droppedOff.contains(entry);

  bool isRecording(String accountId) => _recording.contains(accountId);

  List<CollectionEntry> pendingFor(String accountId) =>
      entriesFor(accountId).where((entry) => !isDroppedOff(entry)).toList();

  Future<void> recordDropOff(
    String accountId,
    List<CollectionEntry> entries,
  ) async {
    if (accountId.isEmpty || _recording.contains(accountId)) return;
    final pending = pendingFor(accountId).toSet();
    final batch = entries.toSet().intersection(pending);
    if (batch.isEmpty) return;

    _recording.add(accountId);
    notifyListeners();
    try {
      final points =
          batch.fold(0, (total, entry) => total + entry.item.greenPoints);
      await FirebaseFirestore.instance.collection('users').doc(accountId).set({
        'reportedRecycling': {
          'items': FieldValue.increment(batch.length),
          'estimatedPoints': FieldValue.increment(points),
          'dropOffs': FieldValue.increment(1),
        },
      }, SetOptions(merge: true));
      _droppedOff.addAll(batch);
    } finally {
      _recording.remove(accountId);
      notifyListeners();
    }
  }

  CollectionEntry add(String accountId, ScannedItem item) {
    final entries = _entries.putIfAbsent(accountId, () => []);
    for (final entry in entries) {
      if (identical(entry.item, item)) return entry;
    }
    final entry = CollectionEntry(item, DateTime.now());
    entries.insert(0, entry);
    notifyListeners();
    return entry;
  }
}
