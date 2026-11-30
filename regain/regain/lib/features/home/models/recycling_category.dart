import 'package:flutter/material.dart';

class RecyclingCategory {
  const RecyclingCategory({
    required this.name,
    required this.itemsCount,
    required this.icon,
    required this.dotColor,
  });

  final String name;
  final int itemsCount;
  final IconData icon;
  final Color dotColor;
}
