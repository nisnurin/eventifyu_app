import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import '../../models/app_user.dart';
import '../../models/event_model.dart';
import '../../models/registration.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/bottom_action_bar.dart';
import '../../widgets/detail_row.dart';
import '../../widgets/state_views.dart';

/// Review-then-confirm step (error prevention: the student checks their own
/// details before a seat is taken). Same flow as the Figma
/// "confirm register user" screen, plus:
///  - an "Edit" shortcut when details are missing (instead of a dead end),
///  - the button wording changes to "Join waiting list" when the event is full,
///  - the result is explained in a message (registered vs waiting list).
class ConfirmRegistrationScreen extends StatelessWidget {
  const ConfirmRegistrationScreen({super.key, required this.eventId});

  final String eventId;

  Future<void> _confirm(
      BuildContext context, EventModel event, AppUser user) async {
    final regs = context.read<RegistrationProvider>();
    final navigator = Navigator.of(context);
    RegistrationStatus? result;

    final ok = await runGuarded(() async {
      result = await regs.register(event, user);
    });
    if (!ok || result == null) return;

    showSnack(result == RegistrationStatus.waitlisted
        ? 'Event is full - you are on the waiting list.'
        : "You're registered! We'll remind you 1 hour before.");

    navigator.pushReplacementNamed(
      AppRoutes.registrationDetail,
      arguments: Registration.idFor(event.id, user.uid),
    );
  }

  @override
  Widget build(BuildContext context) {
    final event =
        context.select<EventProvider, EventModel?>((p) => p.byId(eventId));
    final user = context.watch<AuthProvider>().user;
    final busy = context.select<RegistrationProvider, bool>((p) => p.isBusy);

    if (event == null || user == null) {
      return Scaffold(
        appBar: AppBar(),
        body:
            const EmptyState(icon: Icons.event_busy, title: 'Event not found'),
      );
    }

    final complete = user.hasRegistrationDetails;

    return Scaffold(
      appBar: AppBar(title: const Text('Confirm registration')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: AppText.title),
                const SizedBox(height: AppSpacing.sm),
                DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: AppFormat.date(event.startTime),
                ),
                DetailRow(
                  icon: Icons.schedule,
                  label: 'Time',
                  value: AppFormat.timeRange(event.startTime, event.endTime),
                ),
                DetailRow(
                  icon: Icons.place_outlined,
                  label: 'Location',
                  value: event.venueName,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Your details', style: AppText.title)),
                    AppButton(
                      label: 'Edit',
                      icon: Icons.edit_outlined,
                      variant: AppButtonVariant.text,
                      expand: false,
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.profileSetup),
                    ),
                  ],
                ),
                DetailRow(label: 'Full name', value: user.name),
                DetailRow(label: 'Student ID', value: user.studentId),
                DetailRow(label: 'Phone number', value: user.phone),
                DetailRow(label: 'Faculty', value: user.faculty),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Icon(
                complete ? Icons.info_outline : Icons.warning_amber_rounded,
                color: complete ? AppColors.textSecondary : AppColors.error,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  complete
                      ? 'Make sure your information is correct.'
                      : 'Some details are missing. Tap Edit to complete them.',
                  style: AppText.body.copyWith(
                    color: complete ? AppColors.textSecondary : AppColors.error,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: AppButton(
          label: event.isFull
              ? 'Confirm - join waiting list'
              : 'Confirm registration',
          isLoading: busy,
          onPressed: complete ? () => _confirm(context, event, user) : null,
        ),
      ),
    );
  }
}
