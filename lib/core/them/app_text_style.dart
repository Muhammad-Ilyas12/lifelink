import 'package:flutter/material.dart';
import 'app_color.dart';

class AppTextStyles {
  AppTextStyles._();

  static const String fontFamily = 'Poppins';

  static const TextStyle heading1 = TextStyle(
      fontFamily: fontFamily, fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary);
  static const TextStyle heading2 = TextStyle(
      fontFamily: fontFamily, fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary);
  static const TextStyle heading3 = TextStyle(
      fontFamily: fontFamily, fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary);

  static const TextStyle bodyLarge = TextStyle(
      fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.normal, color: AppColors.textPrimary);
  static const TextStyle bodyMedium = TextStyle(
      fontFamily: fontFamily, fontSize: 14, fontWeight: FontWeight.normal, color: AppColors.textSecondary);
  static const TextStyle bodySmall = TextStyle(
      fontFamily: fontFamily, fontSize: 12, fontWeight: FontWeight.normal, color: AppColors.textSecondary);

  static const TextStyle button = TextStyle(
      fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textOnPrimary);
  static const TextStyle label = TextStyle(
      fontFamily: fontFamily, fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary);
  static const TextStyle hint = TextStyle(
      fontFamily: fontFamily, fontSize: 14, fontWeight: FontWeight.normal, color: AppColors.textHint);
}