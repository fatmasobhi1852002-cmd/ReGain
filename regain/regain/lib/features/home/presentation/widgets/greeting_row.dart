import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class GreetingRow extends StatelessWidget {
  const GreetingRow({
    super.key,
    required this.userName,
    required this.streakDays,
  });

  final String userName;
  final int streakDays;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Stack(
          children: [
            const CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.mint,
              child: CircleAvatar(
                radius: 21,
                backgroundColor: AppColors.tile,
                child: Icon(Icons.person, color: AppColors.primary),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textMuted)),
              Text(
                userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.goldSoft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_fire_department,
                  size: 18, color: Color(0xFFE65100)),
              const SizedBox(width: 4),
              Text(
                '$streakDays Days',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
