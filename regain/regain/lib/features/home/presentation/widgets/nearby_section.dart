import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../models/drop_off_point.dart';
import 'nearby_drop_off_card.dart';
import 'section_header.dart';

class NearbySection extends StatelessWidget {
  const NearbySection({
    super.key,
    required this.point,
    this.onMapViewTap,
    this.onDirectionsTap,
    this.onBookmarkTap,
    this.bookmarked = false,
  });

  final DropOffPoint point;
  final VoidCallback? onMapViewTap;
  final VoidCallback? onDirectionsTap;
  final VoidCallback? onBookmarkTap;
  final bool bookmarked;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionHeader(
          title: 'Nearby Drop-off Points',
          dotColor: AppColors.primary,
          actionLabel: 'Map View',
          actionIcon: Icons.map_outlined,
          onActionTap: onMapViewTap,
        ),
        const SizedBox(height: 12),
        NearbyDropOffCard(
          point: point,
          onDirectionsTap: onDirectionsTap,
          onBookmarkTap: onBookmarkTap,
          bookmarked: bookmarked,
        ),
      ],
    );
  }
}
