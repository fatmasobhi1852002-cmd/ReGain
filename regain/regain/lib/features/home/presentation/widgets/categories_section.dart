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
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 12.0;
            final columns = constraints.maxWidth >= 760 ? 4 : 2;
            final width =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final category in categories)
                  SizedBox(
                    width: width,
                    child: CategoryTile(
                      category: category,
                      onTap: onCategoryTap == null
                          ? null
                          : () => onCategoryTap!(category),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
