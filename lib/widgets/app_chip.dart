import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';

/// One chip style for category pills, interest picker and filters.
/// Selected = purple fill + check/icon; unselected = white outline.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.onPrimary : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: StadiumBorder(
          side: BorderSide(
              color: selected ? AppColors.primary : AppColors.border),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected || icon != null) ...[
                    Icon(selected && icon == null ? Icons.check : icon,
                        size: 16, color: fg),
                    const SizedBox(width: AppSpacing.xs + 2),
                  ],
                  Text(label,
                      style: AppText.caption.copyWith(color: fg, fontSize: 13)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontal single-select row (home category filter).
class ChipRow extends StatelessWidget {
  const ChipRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.iconFor,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;
  final IconData? Function(String option)? iconFor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.minTouch,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.screen,
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, i) => Center(
          child: AppChip(
            label: options[i],
            icon: iconFor?.call(options[i]),
            selected: options[i] == selected,
            onTap: () => onSelected(options[i]),
          ),
        ),
      ),
    );
  }
}

/// Wrapping multi-select (interests, preferred categories, event tags).
class MultiChipSelector extends StatelessWidget {
  const MultiChipSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<String> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final option in options)
          AppChip(
            label: option,
            selected: selected.contains(option),
            onTap: () {
              final next = [...selected];
              next.contains(option) ? next.remove(option) : next.add(option);
              onChanged(next);
            },
          ),
      ],
    );
  }
}
