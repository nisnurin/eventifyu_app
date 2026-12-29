import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';

enum AppButtonVariant { primary, secondary, text, danger }

/// THE button for the whole app (one widget replaces ~20 hand-styled buttons).
///
/// - primary: gradient (Figma style), reserved for ONE main action per screen
///   and placed in the bottom thumb zone.
/// - secondary: outlined, supporting action.
/// - text: low-emphasis.
/// - danger: red text only (destructive actions are visually quiet so they
///   are not tapped by accident, and always paired with a confirm dialog).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final button = switch (variant) {
      AppButtonVariant.primary => _primary(),
      AppButtonVariant.secondary => _secondary(),
      AppButtonVariant.text => _text(AppColors.primaryDark),
      AppButtonVariant.danger => _text(AppColors.error),
    };
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }

  Widget _content(Color color) {
    if (isLoading) {
      return SizedBox(
        height: 22,
        width: 22,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: color),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: color),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: AppText.button.copyWith(color: color),
          ),
        ),
      ],
    );
  }

  Widget _primary() => Opacity(
        opacity: _enabled || isLoading ? 1 : 0.5,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: AppRadius.field,
            ),
            child: InkWell(
              borderRadius: AppRadius.field,
              onTap: _enabled ? onPressed : null,
              child: Container(
                constraints:
                    const BoxConstraints(minHeight: AppSizes.buttonHeight),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
                child: _content(Colors.white),
              ),
            ),
          ),
        ),
      );

  Widget _secondary() => OutlinedButton(
        onPressed: _enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSizes.buttonHeight),
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.field),
        ),
        child: _content(AppColors.primaryDark),
      );

  Widget _text(Color color) => TextButton(
        onPressed: _enabled ? onPressed : null,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, AppSizes.minTouch),
          foregroundColor: color,
        ),
        child: _content(color),
      );
}
