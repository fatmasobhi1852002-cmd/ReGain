import 'package:flutter/material.dart';

class RecyclingCategory {
  const RecyclingCategory({
    required this.name,
    required this.itemsCount,
    required this.icon,
    required this.imagePath,
  });

  final String name;
  final int itemsCount;
  final IconData icon;
  final String imagePath;
}
