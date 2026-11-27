import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';


class PlaceholderScreen extends StatelessWidget {
  final String name;
  const PlaceholderScreen(this.name, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Navigator.canPop(context) ? AppBar(title: Text(name)) : null,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.construction_rounded, size: 48),
            const SizedBox(height: 12),
            Text(name, style: AppTextStyles.h2),
            const SizedBox(height: 4),
            const Text('Coming soon', style: AppTextStyles.body),
          ],
        ),
      ),
    );
  }
}
