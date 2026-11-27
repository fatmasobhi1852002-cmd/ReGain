import 'package:flutter/material.dart';

class MapColors {
  MapColors._();

  static const Color primaryGreen = Color(0xFF006B2D);
  static const Color darkGreen = Color(0xFF0F1F16);
  static const Color lightGreen = Color(0xFFDAEDDF);
  static const Color softGreen = Color(0xFF376549);
  static const Color brightGreen = Color(0xFF05873B);
  static const Color mutedGreen = Color(0xFF6E7A6D);
  static const Color chipGreen = Color(0xFFDAEDDF);

  static const Color white = Color(0xFFFFFFFF);
  static const Color white20 = Color(0x33FFFFFF);
  static const Color white90 = Color(0xE6FFFFFF);
  static const Color white95 = Color(0xF2FFFFFF);
  static const Color greenShadow = Color(0x22006B2D);
  static const Color darkShadow = Color(0x0A0F1F16);
  static const Color background = Color(0xFFFFFFFF);
  static const Color mapBackground = Color(0xFFDAEDDF);
  static const Color darkText = Color(0xFF0F1F16);
  static const Color bodyText = Color(0xFF3E4A3E);
  static const Color grayText = Color(0xFF6E7A6D);
  static const Color lightGray = white95;
  static const Color borderGray = Color(0x336E7A6D);
}

class MapTextStyles {
  MapTextStyles._();

  static const TextStyle appBarTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: MapColors.darkGreen,
  );

  static const TextStyle appBarSubtitle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: MapColors.grayText,
  );

  static const TextStyle searchHint = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: MapColors.grayText,
  );

  static const TextStyle chipLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle markerLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: MapColors.darkText,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: MapColors.darkText,
  );

  static const TextStyle cardSubtitle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: MapColors.primaryGreen,
  );

  static const TextStyle cardLink = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: MapColors.primaryGreen,
  );

  static const TextStyle tagLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: MapColors.bodyText,
  );

  static const TextStyle spotsBadge = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: MapColors.primaryGreen,
  );

  static const TextStyle navLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
  );
}
