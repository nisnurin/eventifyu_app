import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/formatters.dart';
import '../models/availability_slot.dart';
import 'app_button.dart';
import 'app_chip.dart';

/// Lets a student define weekly free-time windows (profile setup step).
/// Tap "Add time slot" -> pick weekday + start/end time.
class AvailabilityEditor extends StatelessWidget {
  const AvailabilityEditor({
    super.key,
    required this.slots,
    required this.onChanged,
  });

  final List<AvailabilitySlot> slots;
  final ValueChanged<List<AvailabilitySlot>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (slots.isEmpty)
          Text('No slots added - events at any time can be suggested.',
              style: AppText.bodyMuted)
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final slot in slots)
                InputChip(
                  label: Text(slot.label, style: AppText.caption),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  deleteButtonTooltipMessage: 'Remove ${slot.label}',
                  onDeleted: () => onChanged([...slots]..remove(slot)),
                ),
            ],
          ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: 'Add time slot',
          icon: Icons.add,
          variant: AppButtonVariant.secondary,
          expand: false,
          onPressed: () async {
            final slot = await _pickSlot(context);
            if (slot != null && !slots.contains(slot)) {
              onChanged([...slots, slot]);
            }
          },
        ),
      ],
    );
  }

  Future<AvailabilitySlot?> _pickSlot(BuildContext context) {
    return showModalBottomSheet<AvailabilitySlot>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _SlotSheet(),
    );
  }
}

class _SlotSheet extends StatefulWidget {
  const _SlotSheet();

  @override
  State<_SlotSheet> createState() => _SlotSheetState();
}

class _SlotSheetState extends State<_SlotSheet> {
  int _weekday = DateTime.monday;
  TimeOfDay _start = const TimeOfDay(hour: 14, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 18, minute: 0);

  int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  Future<void> _pick(bool isStart) async {
    final picked = await showTimePicker(
        context: context, initialTime: isStart ? _start : _end);
    if (picked == null) return;
    setState(() => isStart ? _start = picked : _end = picked);
  }

  @override
  Widget build(BuildContext context) {
    final valid = _minutes(_end) > _minutes(_start);
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg,
          MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add a free time slot', style: AppText.title),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (var d = 1; d <= 7; d++)
                AppChip(
                  label: AppFormat.weekday(d),
                  selected: _weekday == d,
                  onTap: () => setState(() => _weekday = d),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'From ${_start.format(context)}',
                  variant: AppButtonVariant.secondary,
                  onPressed: () => _pick(true),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  label: 'To ${_end.format(context)}',
                  variant: AppButtonVariant.secondary,
                  onPressed: () => _pick(false),
                ),
              ),
            ],
          ),
          if (!valid)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text('End time must be after start time.',
                  style: AppText.caption.copyWith(color: AppColors.error)),
            ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Add slot',
            onPressed: valid
                ? () => Navigator.pop(
                      context,
                      AvailabilitySlot(
                        weekday: _weekday,
                        startMinute: _minutes(_start),
                        endMinute: _minutes(_end),
                      ),
                    )
                : null,
          ),
        ],
      ),
    );
  }
}
