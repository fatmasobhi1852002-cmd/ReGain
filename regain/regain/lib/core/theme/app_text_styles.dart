import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle h1 = TextStyle(
      fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textDark, height: 1.2);

  static const TextStyle h2 = TextStyle(
      fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textDark);

  static const TextStyle h3 = TextStyle(
      fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark);

  static const TextStyle body = TextStyle(
      fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textGrey, height: 1.5);

  static const TextStyle label = TextStyle(
      fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark);

  static const TextStyle caption = TextStyle(
      fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textGrey);

  static const TextStyle button = TextStyle(
      fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white);
}
