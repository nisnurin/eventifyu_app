import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../algorithms/recommendation_engine.dart';
import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import '../../models/event_model.dart';
import '../../models/registration.dart';
import '../../providers/event_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/personalization_state.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/add_to_calendar_button.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/bottom_action_bar.dart';
import '../../widgets/detail_row.dart';
import '../../widgets/event_thumbnail.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';

/// Event details.
///
/// Event details. Facts come first, the distance and map link serve the GPS
/// requirement, and the single primary button is pinned to the bottom with a
/// label that follows the registration state.
class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    final event =
        context.select<EventProvider, EventModel?>((p) => p.byId(eventId));
    final reg = context.watch<RegistrationProvider>().forEvent(eventId);
    final scored = context.select<PersonalizationState, ScoredEvent?>(
        (s) => s.ranked.where((x) => x.event.id == eventId).firstOrNull);
    final location = context.watch<LocationProvider>();

    if (event == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy,
          title: 'Event not found',
          message: 'It may have been removed by the organizer.',
        ),
      );
    }

    final distance = location.distanceKmTo(event);
    final hasActiveReg =
        reg != null && reg.status != RegistrationStatus.cancelled;

    return Scaffold(
      appBar: AppBar(title: const Text('Event details')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          EventThumbnail(
            category: event.category,
            imageUrl: event.imageUrl,
            width: double.infinity,
            height: 170,
            radius: AppRadius.lg,
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              StatusBadge(
                label: event.category,
                icon: Icons.category_outlined,
                color: AppColors.primaryDark,
              ),
              if (hasActiveReg)
                StatusBadge.registration(reg.status)
              else
                StatusBadge.capacity(event),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(event.title, style: AppText.headline),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              children: [
                DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: AppFormat.dayHeader(event.startTime),
                ),
                DetailRow(
                  icon: Icons.schedule,
                  label: 'Time',
                  value: AppFormat.timeRange(event.startTime, event.endTime),
                ),
                DetailRow(
                  icon: Icons.place_outlined,
                  label: distance == null
                      ? 'Location'
                      : 'Location  -  ${AppFormat.distance(distance)} from you',
                  value: event.venueName,
                ),
                if (event.coordinates != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppButton(
                      label: 'Open in Google Maps',
                      icon: Icons.map_outlined,
                      variant: AppButtonVariant.text,
                      expand: false,
                      onPressed: () =>
                          runGuarded(() => location.openInMaps(event)),
                    ),
                  ),
                DetailRow(
                  icon: Icons.person_outline,
                  label: 'Organizer',
                  value: event.organizerName,
                ),
                DetailRow(
                  icon: Icons.groups_outlined,
                  label: 'Seats',
                  value:
                      '${event.registeredCount} / ${event.capacity} registered'
                      '${event.waitlistCount > 0 ? '  -  ${event.waitlistCount} waiting' : ''}',
                ),
              ],
            ),
          ),
          if (scored != null && scored.reasons.isNotEmpty && !hasActiveReg) ...[
            const SizedBox(height: AppSpacing.lg),
            _WhyRecommended(scored: scored),
          ],
          if (event.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            Text('About this event', style: AppText.title),
            const SizedBox(height: AppSpacing.sm),
            Text(event.description, style: AppText.body),
          ],
          const SizedBox(height: AppSpacing.xl),
          AddToCalendarButton(events: [event]),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: _PrimaryAction(event: event, reg: reg),
      ),
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  const _PrimaryAction({required this.event, required this.reg});

  final EventModel event;
  final Registration? reg;

  @override
  Widget build(BuildContext context) {
    if (event.hasEnded(DateTime.now())) {
      return const AppButton(label: 'Event has ended', onPressed: null);
    }

    final r = reg;
    if (r != null && r.status != RegistrationStatus.cancelled) {
      return AppButton(
        label: r.status == RegistrationStatus.waitlisted
            ? 'On waiting list - view status'
            : 'View my ticket',
        icon: Icons.confirmation_number_outlined,
        onPressed: () => Navigator.pushNamed(
            context, AppRoutes.registrationDetail,
            arguments: r.id),
      );
    }

    return AppButton(
      label: event.isFull ? 'Join waiting list' : 'Register',
      icon: event.isFull ? Icons.hourglass_top : Icons.how_to_reg_outlined,
      onPressed: () => Navigator.pushNamed(
          context, AppRoutes.confirmRegistration,
          arguments: event.id),
    );
  }
}

/// Shows the Weighted Scoring result: match % + each reason. Transparent
/// recommendations build trust and are easy to explain in the viva.
class _WhyRecommended extends StatelessWidget {
  const _WhyRecommended({required this.scored});

  final ScoredEvent scored;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.primarySoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.recommend_outlined,
                  color: AppColors.primary, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text('${AppFormat.percent(scored.score)} match for you',
                  style: AppText.subtitle),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final reason in scored.reasons)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check, size: 16, color: AppColors.success),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(reason, style: AppText.body)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
