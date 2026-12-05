import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/drop_off_point.dart';
import '../models/recycling_category.dart';

/// بيانات تجريبية. بعدين بتتبدل بـ Repository / API / State management.
class HomeMockData {
  HomeMockData._();

  static const String userName = 'Mario Romany';
  static const int streakDays = 5;
  static const double divertedKg = 14.2;
  static const double co2SavedKg = 28.4;

  static const List<RecyclingCategory> categories = [
    RecyclingCategory(
      name: 'Plastic',
      itemsCount: 25,
      icon: Icons.local_drink_outlined,
      imagePath: 'assets/images/category-plastic.jpg',
    ),
    RecyclingCategory(
      name: 'Paper',
      itemsCount: 18,
      icon: Icons.inventory_2_outlined,
      imagePath: 'assets/images/category-paper.jpg',
    ),
    RecyclingCategory(
      name: 'Metal',
      itemsCount: 12,
      icon: Icons.recycling_rounded,
      imagePath: 'assets/images/category-metal.jpg',
    ),
    RecyclingCategory(
      name: 'Glass',
      itemsCount: 8,
      icon: Icons.wine_bar_outlined,
      imagePath: 'assets/images/category-glass.jpg',
    ),
  ];

  static const DropOffPoint nearbyPoint = DropOffPoint(
    name: 'Green Hub Central',
    distanceKm: 2.5,
    rating: 4.9,
    reviewsCount: 128,
    openUntil: '7:00 PM',
    imagePath: 'assets/images/green_hub.png',
    isOfficialPartner: true,
    extraMaterials: 1,
    materials: [
      MaterialTag('Plastic', AppColors.primary),
      MaterialTag('Metal', Color(0xFF4F7F62)),
      MaterialTag('Paper', AppColors.gold),
    ],
  );
}
