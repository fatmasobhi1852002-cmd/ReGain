import 'package:flutter/material.dart';

class MaterialTag {
  const MaterialTag(this.label, this.color);
  final String label;
  final Color color;
}

class DropOffPoint {
  const DropOffPoint({
    required this.name,
    required this.distanceKm,
    required this.rating,
    required this.reviewsCount,
    required this.openUntil,
    required this.imagePath,
    required this.materials,
    this.extraMaterials = 0,
    this.isOfficialPartner = false,
  });

  final String name;
  final double distanceKm;
  final double rating;
  final int reviewsCount;
  final String openUntil;
  final String imagePath;
  final List<MaterialTag> materials;
  final int extraMaterials;
  final bool isOfficialPartner;
}
