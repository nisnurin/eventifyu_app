import 'package:material_ui/material_ui.dart';

/// Colour tokens taken from the Evenro event-booking template (orange accent,
/// charcoal buttons, off-white canvas).
///
/// Q&A: "Why two oranges?"
/// - [primary] #F76C11 is the template orange. It is only 2.95:1 against white,
///   so it is used for fills and large shapes, with dark [onPrimary] text on it
///   (5.7:1), never white text.
/// - [primaryDark] #B8480A is the same hue darkened for small orange text and
///   icons on white or the light tint (5.1:1 / 4.8:1).
/// - Primary buttons are charcoal with white text (13.7:1), as in the template.
/// - Status colours are always paired with an icon + label, never colour alone.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFFF76C11);
  static const Color primaryDark = Color(0xFFB8480A);
  static const Color primarySoft = Color(0xFFFEF1E6); // chips / placeholders
  static const Color onPrimary = Color(0xFF1B1C24); // text on orange fills

  // Charcoal (primary buttons, dark header)
  static const Color charcoal = Color(0xFF2A2D36);
  static const Color charcoalLight = Color(0xFF3E414A);
  static const Color charcoalDeep = Color(0xFF242632);

  // Neutrals
  static const Color background = Color(0xFFFBFBFB);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE8E8EC);
  static const Color textPrimary = Color(0xFF1F2029);
  static const Color textSecondary = Color(0xFF5F6270);
  static const Color textOnDark = Colors.white;

  // Semantic
  static const Color success = Color(0xFF16784A);
  static const Color warning = Color(0xFF8F5200);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF3558C8);

  /// Primary button fill (template "SIGN IN" / "BUY A TICKET").
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF30323B), charcoal],
  );

  /// Dark header behind the Home greeting and search.
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [charcoalLight, charcoalDeep],
  );
}
