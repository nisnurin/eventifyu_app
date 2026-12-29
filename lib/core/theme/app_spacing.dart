import 'package:material_ui/material_ui.dart';

/// Spacing / radius / size tokens (4-pt grid).
/// Using tokens instead of magic numbers = consistent rhythm (HCI: consistency).
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Standard screen padding.
  static const EdgeInsets screen = EdgeInsets.symmetric(horizontal: lg);
}

class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;

  static BorderRadius get card => BorderRadius.circular(lg);
  static BorderRadius get field => BorderRadius.circular(md);
  static BorderRadius get pill => BorderRadius.circular(999);
}

class AppSizes {
  AppSizes._();

  /// Minimum touch target (Material = 48dp, Apple HIG = 44pt).
  /// The Figma had ~32dp icons/chips; we enforce 48.
  static const double minTouch = 48;

  /// Smallest tappable height we allow on chips and segments.
  static const double touchTarget = 44;
  static const double buttonHeight = 52;
  static const double thumbnail = 64;
}

class AppMotion {
  AppMotion._();

  /// Zero when the OS "reduce motion" setting is on.
  static Duration of(BuildContext context, [int milliseconds = 200]) =>
      MediaQuery.of(context).disableAnimations
          ? Duration.zero
          : Duration(milliseconds: milliseconds);
}
