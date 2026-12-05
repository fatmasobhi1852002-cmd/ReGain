import 'package:flutter/material.dart';

import '../../../core/data/mock_data.dart';
import '../../../core/navigation/app_tab_navigation.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/bottom_nav_bar.dart';
import '../../map/screens/recycling_map_screen.dart';
import '../presentation/widgets/eco_tip_card.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key, this.query = ''});

  final String query;

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  static const _guideTitle = 'How to Properly Rinse Plastic Containers';
  static const _guideBody =
      'Empty the container, rinse away residue with a little water, and let it dry. Check whether the drop-off point accepts the cap and label.';
  late final _query = TextEditingController(text: widget.query);
  String _filter = 'All';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<String> get _words => _query.text
      .toLowerCase()
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();

  bool _matches(String text) {
    final normalized = text.toLowerCase();
    return _words.every((word) =>
        normalized.contains(word) ||
        (word.length > 2 &&
            word.endsWith('s') &&
            normalized.contains(word.substring(0, word.length - 1))));
  }

  @override
  Widget build(BuildContext context) {
    final items = MockData.items.where((item) {
      final synonyms = item.id == MockData.hdpeJug.id
          ? 'milk bottle containers'
          : 'containers';
      return _matches(
          '${item.name} ${item.category} ${item.material} $synonyms');
    }).toList();
    final locations = cairoRecyclingPoints.where((site) {
      final materials = site.materials.join(' ').toLowerCase();
      return _matches('${site.name} $materials') ||
          (_words.any((word) =>
                  word.startsWith('plastic') || word.startsWith('bottle')) &&
              materials.contains('plastic'));
    }).toList();
    final hasGuide = _matches('$_guideTitle bottles recycling cleaning');
    final counts = {
      'All': items.length + locations.length + (hasGuide ? 1 : 0),
      'Items': items.length,
      'Locations': locations.length,
      'Guides': hasGuide ? 1 : 0,
    };

    return Scaffold(
      appBar: AppBar(title: const AppBrand(section: 'Home')),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 0,
        onTap: (index) => selectAppTab(context, index),
        onScanTap: () => openAppScanner(context),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _query,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search recyclables, locations...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: () => setState(_query.clear),
                                icon: const Icon(Icons.close),
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Filter results',
                    onPressed: _pickFilter,
                    icon: const Icon(Icons.tune),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final entry in counts.entries)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${entry.key}  ${entry.value}'),
                          selected: _filter == entry.key,
                          selectedColor: AppColors.primary,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                              color: _filter == entry.key
                                  ? Colors.white
                                  : AppColors.textDark),
                          side: BorderSide.none,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _filter = entry.key),
                        ),
                      ),
                  ],
                ),
              ),
              if (_filter == 'All' || _filter == 'Items') ...[
                _section(context, 'Recyclable Items', '${items.length} matches',
                    AppColors.primary),
                for (final item in items)
                  _card(
                    leading: _photo(item.id == MockData.petBottle.id
                        ? 'assets/images/pet_bottle.png'
                        : 'assets/images/hdpe-milk-jug.png'),
                    title: item.id == MockData.petBottle.id
                        ? 'PET Water Bottle'
                        : item.name,
                    subtitle: 'Plastic #${item.resinCode}',
                    trailing: Chip(
                      label: Text('+${item.points} pts'),
                      backgroundColor: AppColors.goldSoft,
                      side: BorderSide.none,
                      visualDensity: VisualDensity.compact,
                    ),
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (dialog) => AlertDialog(
                        title: Text(item.name),
                        content: Text(
                          '${item.material}\nResin code: ${item.resinCode}',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialog),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
              if (_filter == 'All' || _filter == 'Locations') ...[
                _section(context, 'Nearby Locations',
                    '${locations.length} matches', AppColors.gold),
                for (final site in locations)
                  _card(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.mint,
                      foregroundColor: AppColors.primary,
                      child: Icon(Icons.recycling),
                    ),
                    title: site.name,
                    subtitle: site.materials.join(' · '),
                    trailing: const Icon(Icons.directions_outlined,
                        color: AppColors.primary),
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.dropOffPoints,
                      arguments: site,
                    ),
                  ),
              ],
              if (_filter == 'All' || _filter == 'Guides') ...[
                _section(context, 'Eco Tips & Guides',
                    hasGuide ? '1 guide' : '0 guides', AppColors.primaryDark),
                if (hasGuide)
                  _card(
                    leading: _photo('assets/images/rinse-plastic-guide.png'),
                    title: _guideTitle,
                    subtitle: 'Recycling guide · 2 min read',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (dialog) => AlertDialog(
                        title: const Text(_guideTitle),
                        content: const Text(_guideBody),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(dialog),
                              child: const Text('Close'))
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                const EcoTipCard(
                  title: 'Quick Eco Fact',
                  message:
                      'Check with the drop-off point before removing bottle caps.',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickFilter() async {
    final filter = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final filter in ['All', 'Items', 'Locations', 'Guides'])
              ListTile(
                  title: Text(filter),
                  onTap: () => Navigator.pop(sheet, filter)),
          ],
        ),
      ),
    );
    if (mounted && filter != null) setState(() => _filter = filter);
  }

  Widget _photo(String path) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(path, width: 58, height: 58, fit: BoxFit.cover),
      );

  Widget _section(
          BuildContext context, String title, String count, Color color) =>
      Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 8),
        child: Row(
          children: [
            CircleAvatar(radius: 4, backgroundColor: color),
            const SizedBox(width: 8),
            Expanded(
                child: Text(title,
                    style: Theme.of(context).textTheme.titleMedium)),
            Text(count, style: const TextStyle(color: AppColors.textGrey)),
          ],
        ),
      );

  Widget _card({
    required Widget leading,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) =>
      Card(
        margin: const EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
        elevation: 0,
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          leading: leading,
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle),
          trailing: trailing,
          onTap: onTap,
        ),
      );
}
