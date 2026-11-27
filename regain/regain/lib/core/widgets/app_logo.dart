import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final double borderRadius;

  const AppLogo({
    super.key,
    this.size = 32,
    this.borderRadius = 0,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        'assets/Regain Eco Renewal Logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: 'ReGain logo',
      ),
    );
  }
}
