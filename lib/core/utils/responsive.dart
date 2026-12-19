import 'package:flutter/material.dart';

/// Design UI kit 375px width (standard mobile) ke hisab se banaya gaya
/// maan kar chalte hain. Ye extension current device ki width/height ke
/// mutabiq sab values proportionally scale kar deta hai.
///
/// Usage: context.w(16)  → padding/width scale
///        context.h(24)  → height scale
///        context.sp(16) → font size scale
extension Responsive on BuildContext {
  static const double _designWidth = 375.0;
  static const double _designHeight = 812.0;

  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Width ke hisab se scale (padding, icon size, width waghera)
  double w(double size) => size * (screenWidth / _designWidth);

  /// Height ke hisab se scale (vertical spacing)
  double h(double size) => size * (screenHeight / _designHeight);

  /// Font size scale — bohot chhota/bada na ho is liye clamp lagaya hai
  double sp(double size) {
    final scale = screenWidth / _designWidth;
    return (size * scale).clamp(size * 0.85, size * 1.25);
  }

  /// Tablet check — 600dp se zyada width ko tablet maante hain
  bool get isTablet => screenWidth >= 600;

  /// Chhoti height wale phones (SE jaise) ke liye
  bool get isSmallHeight => screenHeight < 700;
}