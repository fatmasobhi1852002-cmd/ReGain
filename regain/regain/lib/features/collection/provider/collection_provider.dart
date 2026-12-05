import 'package:flutter/foundation.dart';

import '../../scan/models/scanned_item.dart';

class CollectionEntry {
  const CollectionEntry(this.item, this.createdAt);

  final ScannedItem item;
  final DateTime createdAt;
}

class CollectionProvider extends ChangeNotifier {
  final _entries = <String, List<CollectionEntry>>{};

  List<CollectionEntry> entriesFor(String accountId) =>
      List.unmodifiable(_entries[accountId] ?? const <CollectionEntry>[]);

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
