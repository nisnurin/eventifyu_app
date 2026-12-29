import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../models/event_model.dart';
import '../models/registration.dart';

/// Small pill showing a status. Always icon + text + colour (never colour
/// alone) so it is readable for colour-blind users.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  factory StatusBadge.registration(RegistrationStatus status) {
    switch (status) {
      case RegistrationStatus.registered:
        return const StatusBadge(
            label: 'Registered',
            icon: Icons.check_circle,
            color: AppColors.success);
      case RegistrationStatus.waitlisted:
        return const StatusBadge(
            label: 'Waiting list',
            icon: Icons.hourglass_top,
            color: AppColors.warning);
      case RegistrationStatus.attended:
        return const StatusBadge(
            label: 'Attended', icon: Icons.verified, color: AppColors.info);
      case RegistrationStatus.cancelled:
        return const StatusBadge(
            label: 'Cancelled', icon: Icons.cancel, color: AppColors.error);
    }
  }

  /// "Full - waiting list" or "12 spots left".
  factory StatusBadge.capacity(EventModel e) => e.isFull
      ? const StatusBadge(
          label: 'Full - waiting list',
          icon: Icons.hourglass_top,
          color: AppColors.warning)
      : StatusBadge(
          label: '${e.spotsLeft} spots left',
          icon: Icons.event_seat,
          color: AppColors.success);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xs + 1),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(label, style: AppText.caption.copyWith(color: color)),
        ],
      ),
    );
  }
}
