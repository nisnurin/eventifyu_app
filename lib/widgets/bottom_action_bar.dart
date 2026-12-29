import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';

/// Sticky bar pinned to the bottom of a screen that holds the main CTA.
///
/// THUMB ZONE: the Figma already put "Register" / "Confirm Registration" at the
/// bottom; we make that a rule for EVERY primary action (Register, Save,
/// Add to calendar, Scan QR, Create event). Bottom-centre is the easiest area
/// to reach with one thumb on a phone.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
          child: child,
        ),
      ),
    );
  }
}
