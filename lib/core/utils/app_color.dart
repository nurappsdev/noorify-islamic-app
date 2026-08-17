import 'package:flutter/material.dart';

import 'package:first_project/core/theme/brand_colors.dart';

abstract final class AppColor {
  static const primary = BrandColors.primary;
  static const primaryDark = BrandColors.primaryDark;
  static const primaryLight = BrandColors.primaryLight;

  static const authBackground = Colors.white;
  static const authFieldBorder = Color(0xFFDDE8C1);
  static const authHint = Color(0xFFB8B8B8);
  static const authIcon = Color(0xFFB8B8B8);
  static const authLogo = Color(0xFF7D8765);
  static const forgotPassword = Color(0xFFD1212C);
  static const createAccount = Color(0xFF20C463);
}
