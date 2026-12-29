import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/errors/error_messages.dart';
import '../../core/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/registration.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/app_segmented_control.dart';
import '../../widgets/event_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';

enum _Filter { upcoming, past }

/// My Events. Figma labelled the two tabs "My Event" and "Past Event" under a
/// "My Event" title (confusing); renamed to Upcoming / Past.
/// The toggle sits at the top but the list is large, tappable cards, so
/// the thumb mostly works in the middle/bottom of the screen.
class MyEventsTab extends StatefulWidget {
  const MyEventsTab({super.key});

  @override
  State<MyEventsTab> createState() => _MyEventsTabState();
}

class _MyEventsTabState extends State<MyEventsTab> {
  _Filter _filter = _Filter.upcoming;

  @override
  Widget build(BuildContext context) {
    final regs = context.watch<RegistrationProvider>();
    final list = _filter == _Filter.upcoming ? regs.upcoming : regs.past;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
            child: Text('My Events', style: AppText.headline),
          ),
          Padding(
            padding: AppSpacing.screen,
            child: AppSegmentedControl<_Filter>(
              options: const {
                _Filter.upcoming: 'Upcoming',
                _Filter.past: 'Past',
              },
              selected: _filter,
              onChanged: (f) => setState(() => _filter = f),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: regs.isLoading
                ? const LoadingView()
                : regs.error != null
                    ? ErrorState(message: ErrorMessages.from(regs.error!))
                    : list.isEmpty
                        ? EmptyState(
                            icon: Icons.confirmation_number_outlined,
                            title: _filter == _Filter.upcoming
                                ? 'No upcoming events'
                                : 'No past events yet',
                            message: _filter == _Filter.upcoming
                                ? 'Register for an event and your ticket will appear here.'
                                : 'Events you attended will be listed here with your certificates.',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
                            itemCount: list.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppSpacing.md),
                            itemBuilder: (_, i) =>
                                _RegistrationTile(reg: list[i]),
                          ),
          ),
        ],
      ),
    );
  }
}

class _RegistrationTile extends StatelessWidget {
  const _RegistrationTile({required this.reg});

  final Registration reg;

  @override
  Widget build(BuildContext context) {
    // Reuses EventCard through the stored event snapshot.
    return EventCard(
      event: reg.eventSnapshot,
      badge: StatusBadge.registration(reg.status),
      onTap: () => Navigator.pushNamed(context, AppRoutes.registrationDetail,
          arguments: reg.id),
    );
  }
}
