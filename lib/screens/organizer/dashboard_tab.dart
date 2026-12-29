import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/errors/error_messages.dart';
import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../widgets/event_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_tile.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';

/// Organizer dashboard: statistics + the organizer's events.
/// "Create event" is a floating button at bottom-right = right-thumb zone.
class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthProvider, String?>((a) => a.uid);
    final provider = context.watch<EventProvider>();
    final now = DateTime.now();

    final events = provider.forOrganizer(uid ?? '')
      ..sort((a, b) {
        // Upcoming first (soonest first), then past (most recent first).
        final aPast = a.hasEnded(now);
        final bPast = b.hasEnded(now);
        if (aPast != bPast) return aPast ? 1 : -1;
        return aPast
            ? b.startTime.compareTo(a.startTime)
            : a.startTime.compareTo(b.startTime);
      });

    final upcoming = events.where((e) => !e.hasEnded(now)).length;
    final seats = events.fold<int>(0, (sum, e) => sum + e.registeredCount);
    final waiting = events.fold<int>(0, (sum, e) => sum + e.waitlistCount);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.pushNamed(context, AppRoutes.eventForm, arguments: null),
        icon: const Icon(Icons.add),
        label: Text('Create event',
            style: AppText.subtitle.copyWith(color: AppColors.onPrimary)),
      ),
      body: SafeArea(
        bottom: false,
        child: provider.isLoading
            ? const LoadingView()
            : provider.error != null
                ? ErrorState(message: ErrorMessages.from(provider.error!))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        96 /* room for the FAB */),
                    children: [
                      Text('Dashboard', style: AppText.headline),
                      Text('Manage events, attendance and certificates',
                          style: AppText.bodyMuted),
                      const SizedBox(height: AppSpacing.lg),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: AppSpacing.md,
                        crossAxisSpacing: AppSpacing.md,
                        childAspectRatio: 1.5,
                        children: [
                          StatTile(
                              icon: Icons.event,
                              label: 'My events',
                              value: '${events.length}'),
                          StatTile(
                              icon: Icons.upcoming_outlined,
                              label: 'Upcoming',
                              value: '$upcoming'),
                          StatTile(
                              icon: Icons.how_to_reg_outlined,
                              label: 'Seats taken',
                              value: '$seats',
                              color: AppColors.success),
                          StatTile(
                              icon: Icons.hourglass_top,
                              label: 'On waiting lists',
                              value: '$waiting',
                              color: AppColors.warning),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const SectionHeader('Your events'),
                      if (events.isEmpty)
                        const EmptyState(
                          icon: Icons.event_note_outlined,
                          title: 'No events yet',
                          message:
                              'Tap "Create event" to publish your first event.',
                        )
                      else
                        for (final e in events)
                          Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.md),
                            child: EventCard(
                              event: e,
                              badge: e.hasEnded(now)
                                  ? const StatusBadge(
                                      label: 'Ended',
                                      icon: Icons.flag_outlined,
                                      color: AppColors.textSecondary)
                                  : StatusBadge.capacity(e),
                              onTap: () => Navigator.pushNamed(
                                  context, AppRoutes.eventManage,
                                  arguments: e.id),
                            ),
                          ),
                    ],
                  ),
      ),
    );
  }
}
