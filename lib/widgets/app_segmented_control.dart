import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';

/// The pill toggle from the Figma (User/Admin, My Event/Past Event).
/// 44dp tall segments, selected segment uses the brand gradient.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  /// value -> label
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: AppRadius.field,
      ),
      child: Row(
        children: [
          for (final entry in options.entries)
            Expanded(
              child: Semantics(
                button: true,
                selected: entry.key == selected,
                // InkWell (not GestureDetector) so keyboard / switch users can
                // focus and activate each segment.
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.sm + 2),
                  onTap: () => onChanged(entry.key),
                  child: AnimatedContainer(
                    duration: AppMotion.of(context, 180),
                    height: AppSizes.touchTarget,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: entry.key == selected
                          ? AppColors.brandGradient
                          : null,
                      borderRadius: BorderRadius.circular(AppRadius.sm + 2),
                    ),
                    child: Text(
                      entry.value,
                      style: AppText.subtitle.copyWith(
                        color: entry.key == selected
                            ? Colors.white
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
