import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import '../../models/event_model.dart';
import '../../models/registration.dart';
import '../../providers/event_provider.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/add_to_calendar_button.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/bottom_action_bar.dart';
import '../../widgets/detail_row.dart';
import '../../widgets/qr_ticket_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';

/// "My ticket": status, QR for attendance, certificate, calendar, cancel.
///
/// Thumb zone layout
///  - Most useful thing (QR / certificate button) is at the top / bottom bar.
///  - "Cancel registration" is a quiet red text button at the very END of the
///    scroll area, AWAY from the bottom bar, and needs a confirm dialog.
///    (Figma had "Download Registration" as the only action; certificates,
///    calendar and cancel are new.)
class RegistrationDetailScreen extends StatelessWidget {
  const RegistrationDetailScreen({super.key, required this.registrationId});

  final String registrationId;

  Future<void> _cancel(BuildContext context, Registration reg) async {
    final regs = context.read<RegistrationProvider>();
    final confirmed = await confirmDialog(
      context,
      title: 'Cancel registration?',
      message: reg.status == RegistrationStatus.waitlisted
          ? 'You will leave the waiting list for "${reg.eventTitle}".'
          : 'Your seat for "${reg.eventTitle}" will be given to the next student.',
      confirmLabel: 'Cancel registration',
      isDestructive: true,
    );
    if (!confirmed) return;
    await runGuarded(() => regs.cancel(reg),
        successMessage: 'Registration cancelled');
  }

  @override
  Widget build(BuildContext context) {
    final regsProvider = context.watch<RegistrationProvider>();
    final reg =
        regsProvider.all.where((x) => x.id == registrationId).firstOrNull;
    final EventModel? liveEvent = context.select<EventProvider, EventModel?>(
        (p) => reg == null ? null : p.byId(reg.eventId));

    if (reg == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const LoadingView(),
      );
    }

    final r = reg;
    final past = r.isPast(DateTime.now());
    final cancellable = r.isActive && !past;

    return Scaffold(
      appBar: AppBar(title: const Text('My ticket')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge.registration(r.status),
                const SizedBox(height: AppSpacing.md),
                Text(r.eventTitle,
                    style: AppText.headline.copyWith(fontSize: 22)),
                const SizedBox(height: AppSpacing.sm),
                DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: AppFormat.date(r.eventStart),
                ),
                DetailRow(
                  icon: Icons.schedule,
                  label: 'Time',
                  value: AppFormat.timeRange(r.eventStart, r.eventEnd),
                ),
                DetailRow(
                  icon: Icons.place_outlined,
                  label: 'Location',
                  value: r.eventVenue,
                ),
                DetailRow(
                    label: 'Registered as',
                    value: '${r.userName}  -  ${r.studentId}'),
                if (r.attendedAt != null)
                  DetailRow(
                    icon: Icons.verified_outlined,
                    label: 'Checked in',
                    value: AppFormat.time(r.attendedAt!),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (r.status == RegistrationStatus.waitlisted)
            const _Notice(
              icon: Icons.hourglass_top,
              color: AppColors.warning,
              text:
                  'The event is full. You will move up automatically when a seat opens - check this screen for updates.',
            )
          else if (r.hasTicket)
            QrTicketCard(data: r.qrData),
          if (r.status == RegistrationStatus.attended &&
              !r.certificateReady) ...[
            const SizedBox(height: AppSpacing.lg),
            const _Notice(
              icon: Icons.workspace_premium_outlined,
              color: AppColors.info,
              text:
                  'Attendance confirmed. Your certificate will appear here once the organizer issues it.',
            ),
          ],
          if (liveEvent != null && r.isActive) ...[
            const SizedBox(height: AppSpacing.lg),
            AddToCalendarButton(events: [liveEvent]),
          ],
          if (cancellable) ...[
            const SizedBox(height: AppSpacing.xxl),
            Center(
              child: AppButton(
                label: 'Cancel registration',
                variant: AppButtonVariant.danger,
                expand: false,
                onPressed: () => _cancel(context, r),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
      bottomNavigationBar: r.certificateReady
          ? BottomActionBar(
              child: AppButton(
                label: 'Download certificate',
                icon: Icons.download_rounded,
                isLoading: regsProvider.isBusy,
                onPressed: () =>
                    runGuarded(() => regsProvider.downloadCertificate(r)),
              ),
            )
          : null,
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: color.withAlpha(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: AppText.body)),
        ],
      ),
    );
  }
}
