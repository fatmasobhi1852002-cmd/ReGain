import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_logo.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({super.key, this.onBellTap, this.onAvatarTap});

  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Flexible(child: AppBrand(section: 'Home', logoSize: 40)),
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
