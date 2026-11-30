import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class DivertedSummaryCard extends StatelessWidget {
  const DivertedSummaryCard({
    super.key,
    required this.divertedKg,
    required this.co2SavedKg,
    this.onHistoryTap,
  });

  final double divertedKg;
  final double co2SavedKg;
  final VoidCallback? onHistoryTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.tile,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.eco_outlined, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$divertedKg kg Diverted',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  'You saved approx. $co2SavedKg kg CO₂',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onHistoryTap,
            child: const Row(
              children: [
                Text(
                  'History',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.primary, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
