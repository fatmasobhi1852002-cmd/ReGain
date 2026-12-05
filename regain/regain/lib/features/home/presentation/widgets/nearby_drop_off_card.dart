import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../models/drop_off_point.dart';

class NearbyDropOffCard extends StatelessWidget {
  const NearbyDropOffCard({
    super.key,
    required this.point,
    this.onDirectionsTap,
    this.onBookmarkTap,
    this.bookmarked = false,
  });

  final DropOffPoint point;
  final VoidCallback? onDirectionsTap;
  final VoidCallback? onBookmarkTap;
  final bool bookmarked;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          _buildImageHeader(),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'ACCEPTED MATERIALS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const Spacer(),
                    if (point.isOfficialPartner) ...[
                      const Icon(Icons.verified_outlined,
                          size: 15, color: AppColors.primary),
                      const SizedBox(width: 4),
                      const Text(
                        'Official Partner',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in point.materials) _MaterialChip(tag: m),
                    if (point.extraMaterials > 0)
                      _MaterialChip(
                        label: '+${point.extraMaterials} more',
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onDirectionsTap,
                        icon: const Icon(Icons.directions, size: 20),
                        label: const Text('Get Directions',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    if (onBookmarkTap != null) ...[
                      const SizedBox(width: 10),
                      IconButton.filledTonal(
                        tooltip: bookmarked
                            ? 'Remove saved location'
                            : 'Save location',
                        onPressed: onBookmarkTap,
                        icon: Icon(bookmarked
                            ? Icons.bookmark
                            : Icons.bookmark_border),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageHeader() {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SizedBox(
        height: 160,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              point.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.primary.withAlpha(70),
                child:
                    const Icon(Icons.storefront, size: 48, color: Colors.white),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xAA000000)],
                ),
              ),
            ),
            if (point.distanceKm != null || point.illustrativePhoto)
              Positioned(
                left: 12,
                top: 12,
                child: _OverlayChip(
                  icon: point.illustrativePhoto
                      ? Icons.image_outlined
                      : Icons.near_me_outlined,
                  text: point.illustrativePhoto
                      ? 'Illustrative photo'
                      : '${point.distanceKm} km away',
                ),
              ),
            if (point.rating != null && point.reviewsCount != null)
              Positioned(
                right: 12,
                top: 12,
                child: _OverlayChip(
                  icon: Icons.star_rounded,
                  iconColor: AppColors.gold,
                  text: '${point.rating} (${point.reviewsCount})',
                ),
              ),
            Positioned(
              left: 14,
              bottom: 12,
              right: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    point.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (point.openUntil != null)
                    Row(
                      children: [
                        const Icon(Icons.access_time,
                            size: 14, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          'Open until ${point.openUntil}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverlayChip extends StatelessWidget {
  const _OverlayChip({
    required this.icon,
    required this.text,
    this.iconColor = AppColors.primary,
  });

  final IconData icon;
  final String text;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(235),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _MaterialChip extends StatelessWidget {
  const _MaterialChip({this.tag, this.label});

  final MaterialTag? tag;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.tile,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tag != null) ...[
            Container(
              width: 7,
              height: 7,
              decoration:
                  BoxDecoration(color: tag!.color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            tag?.label ?? label ?? '',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
