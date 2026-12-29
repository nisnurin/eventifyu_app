import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography hierarchy. Minimum body size is 12sp (Figma used ~8-10sp).
/// Hierarchy: headline > title > body > caption (clear visual hierarchy).
class AppText {
  AppText._();

  static TextStyle _base(double size, FontWeight weight, Color color,
          {double? height}) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );

  static TextStyle get headline =>
      _base(26, FontWeight.w800, AppColors.textPrimary, height: 1.2);
  static TextStyle get title =>
      _base(18, FontWeight.w700, AppColors.textPrimary);
  static TextStyle get subtitle =>
      _base(15, FontWeight.w700, AppColors.textPrimary);
  static TextStyle get body =>
      _base(14, FontWeight.w500, AppColors.textPrimary, height: 1.4);
  static TextStyle get bodyMuted =>
      _base(14, FontWeight.w500, AppColors.textSecondary, height: 1.4);
  static TextStyle get caption =>
      _base(12, FontWeight.w600, AppColors.textSecondary);
  static TextStyle get button =>
      _base(16, FontWeight.w800, AppColors.textOnDark);
  static TextStyle get link =>
      _base(14, FontWeight.w800, AppColors.primaryDark);
}
