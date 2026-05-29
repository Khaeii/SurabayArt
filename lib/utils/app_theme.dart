import 'package:flutter/cupertino.dart';

class AppColors {
  static const brown = Color(0xFF3D2B1F);
  static const brownDark = Color(0xFF2A1D14);
  static const brownLight = Color(0xFF5C3D2E);
  static const cream = Color(0xFFF5F0EA);
  static const creamDark = Color(0xFFEDE5D8);
  static const white = Color(0xFFFFFFFF);
  static const cardBg = Color(0xFFF9F5F0);
  static const green = Color(0xFF34C759);
  static const red = Color(0xFFFF3B30);
  static const yellow = Color(0xFFFFCC00);
  static const textDark = Color(0xFF1A1A1A);
  static const textMid = Color(0xFF555555);
  static const textLight = Color(0xFF999999);
  static const divider = Color(0xFFE0D8CF);
  static const pending = Color(0xFFFFCC00);
}

class AppTextStyles {
  static const heading = TextStyle(
    fontFamily: 'Georgia',
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
    letterSpacing: 0.3,
  );

  static const subheading = TextStyle(
    fontSize: 14,
    color: AppColors.white,
    fontWeight: FontWeight.w400,
  );

  static const cardTitle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.white,
  );

  static const cardNumber = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );

  static const cardSub = TextStyle(fontSize: 11, color: Color(0xFFCCBBA8));

  static const sectionTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
  );

  static const label = TextStyle(fontSize: 12, color: AppColors.textLight);

  static const value = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textDark,
  );
}
