import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({super.key, this.onBellTap, this.onAvatarTap});

  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.eco, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ReGain',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
                height: 1.1,
              ),
            ),
            Text('Home',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ],
        ),
        const Spacer(),
        IconButton(
          onPressed: onBellTap,
          icon: const Icon(Icons.notifications_none_rounded,
              color: AppColors.textDark),
        ),
        GestureDetector(
          onTap: onAvatarTap,
          child: const CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.tile,
            child: Icon(Icons.person, color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}
