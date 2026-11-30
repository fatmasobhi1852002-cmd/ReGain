import 'package:flutter/material.dart';
import '../../models/recycling_category.dart';
import 'category_tile.dart';
import 'section_header.dart';

class CategoriesSection extends StatelessWidget {
  const CategoriesSection({
    super.key,
    required this.categories,
    this.onViewAllTap,
    this.onCategoryTap,
  });

  final List<RecyclingCategory> categories;
  final VoidCallback? onViewAllTap;
  final ValueChanged<RecyclingCategory>? onCategoryTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionHeader(
          title: 'Recycling Categories',
          badgeText: '${categories.length} Active',
          actionLabel: 'View All',
          onActionTap: onViewAllTap,
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.9,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final c in categories)
              CategoryTile(category: c, onTap: () => onCategoryTap?.call(c)),
          ],
        ),
      ],
    );
  }
}
