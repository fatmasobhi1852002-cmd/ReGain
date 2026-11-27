import 'package:flutter/material.dart';

import '../constants/map_colors.dart';

class DropOffInfoCard extends StatelessWidget {
  const DropOffInfoCard({
    super.key,
    required this.title,
    required this.distance,
    this.isOpen = true,
    this.statusLabel,
    this.acceptedMaterials = const [],
    this.bonusPoints = 0,
    this.onNavigate,
    this.onViewDetails,
  });

  final String title;
  final String distance;
  final bool isOpen;
  final String? statusLabel;
  final List<String> acceptedMaterials;
  final int bonusPoints;
  final VoidCallback? onNavigate;
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MapColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(18),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          const SizedBox(height: 14),
          _buildTags(),
          const SizedBox(height: 14),
          _buildViewDetailsLink(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: MapColors.lightGreen,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.recycling,
            color: MapColors.primaryGreen,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: MapTextStyles.cardTitle),
              const SizedBox(height: 3),
              Row(
                children: [
                  Text(distance, style: MapTextStyles.cardSubtitle),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '•',
                      style: TextStyle(color: MapColors.primaryGreen),
                    ),
                  ),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: statusLabel != null
                          ? MapColors.grayText
                          : isOpen
                          ? MapColors.primaryGreen
                          : MapColors.grayText,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    statusLabel ?? (isOpen ? 'Open Now' : 'Closed'),
                    style: MapTextStyles.cardSubtitle.copyWith(
                      color: statusLabel != null
                          ? MapColors.grayText
                          : isOpen
                          ? MapColors.primaryGreen
                          : MapColors.grayText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        GestureDetector(
          onTap: onNavigate,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: MapColors.primaryGreen,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: MapColors.primaryGreen.withAlpha(60),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.navigation_rounded,
              color: MapColors.white,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTags() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ...acceptedMaterials.map((m) => _tag(m)),
        if (bonusPoints > 0) _tag('+$bonusPoints pts', highlight: true),
      ],
    );
  }

  Widget _tag(String label, {bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: highlight ? MapColors.lightGreen : MapColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight ? MapColors.primaryGreen : MapColors.borderGray,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (highlight) ...[
            const Icon(Icons.star, size: 12, color: MapColors.primaryGreen),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: MapTextStyles.tagLabel.copyWith(
              color: highlight ? MapColors.primaryGreen : MapColors.bodyText,
              fontWeight: highlight ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewDetailsLink() {
    return GestureDetector(
      onTap: onViewDetails,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'View Site Guidelines & Schedule',
            style: MapTextStyles.cardLink,
          ),
          SizedBox(width: 4),
          Icon(Icons.chevron_right, color: MapColors.primaryGreen, size: 20),
        ],
      ),
    );
  }
}
