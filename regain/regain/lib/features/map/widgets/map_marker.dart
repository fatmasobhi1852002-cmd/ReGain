import 'package:flutter/material.dart';

import '../constants/map_colors.dart';

enum MarkerType { greenHub, ecoCollect, smartBin, bioPoint, userLocation }

class MapMarkerWidget extends StatelessWidget {
  const MapMarkerWidget({
    super.key,
    required this.type,
    this.label,
    this.onTap,
  });

  final MarkerType type;
  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildIcon(),
          if (label != null) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _labelBackgroundColor,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(20),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                label!,
                style: MapTextStyles.markerLabel.copyWith(
                  color: _labelTextColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color get _labelBackgroundColor {
    if (type == MarkerType.userLocation) return MapColors.darkText;
    return MapColors.white;
  }

  Color get _labelTextColor {
    if (type == MarkerType.userLocation) return MapColors.white;
    return MapColors.darkText;
  }

  Widget _buildIcon() {
    return switch (type) {
      MarkerType.greenHub => _circle(
        size: 48,
        color: MapColors.primaryGreen,
        borderColor: MapColors.white,
        borderWidth: 3,
        icon: Icons.recycling,
        iconColor: MapColors.white,
        iconSize: 24,
        shadow: true,
      ),
      MarkerType.ecoCollect => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: MapColors.primaryGreen,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: MapColors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(
          Icons.inventory_2_outlined,
          color: MapColors.white,
          size: 20,
        ),
      ),
      MarkerType.smartBin => _circle(
        size: 40,
        color: MapColors.white,
        borderColor: MapColors.primaryGreen,
        borderWidth: 2,
        icon: Icons.delete_outline,
        iconColor: MapColors.primaryGreen,
        iconSize: 20,
      ),
      MarkerType.bioPoint => _circle(
        size: 36,
        color: MapColors.primaryGreen,
        icon: Icons.eco,
        iconColor: MapColors.white,
        iconSize: 18,
      ),
      MarkerType.userLocation => _circle(
        size: 42,
        color: MapColors.darkGreen,
        borderColor: MapColors.white,
        borderWidth: 3,
        icon: Icons.person,
        iconColor: MapColors.white,
        iconSize: 20,
        glow: true,
      ),
    };
  }

  Widget _circle({
    required double size,
    required Color color,
    Color? borderColor,
    double borderWidth = 0,
    required IconData icon,
    required Color iconColor,
    required double iconSize,
    bool shadow = false,
    bool glow = false,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: borderColor != null
            ? Border.all(color: borderColor, width: borderWidth)
            : null,
        boxShadow: [
          if (shadow)
            BoxShadow(
              color: color.withAlpha(76),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          if (glow)
            BoxShadow(
              color: color.withAlpha(60),
              blurRadius: 12,
              spreadRadius: 3,
            ),
        ],
      ),
      child: Icon(icon, color: iconColor, size: iconSize),
    );
  }
}
