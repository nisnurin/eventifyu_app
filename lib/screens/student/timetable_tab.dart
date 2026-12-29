import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../algorithms/timetable_generator.dart';
import '../../core/errors/error_messages.dart';
import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/event_model.dart';
import '../../models/registration.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/personalization_state.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/add_to_calendar_button.dart';
import '../../widgets/app_button.dart';
import '../../widgets/bottom_action_bar.dart';
import '../../widgets/event_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';

/// Smart Timetable (new in CSC661).
///
/// Shows, grouped by day:
///   - events the student is already registered for (fixed), and
///   - suggested events: highest match, inside free time, no clashes.
/// The student can untick suggestions, then add everything to Google Calendar
/// with ONE button pinned to the bottom (thumb zone).
///
/// HCI: "visibility of system status" - events the algorithm rejected are
/// listed with the reason (clash / outside free time / low match), so the
/// student never wonders why an event is missing.
class TimetableTab extends StatefulWidget {
  const TimetableTab({super.key});

  @override
  State<TimetableTab> createState() => _TimetableTabState();
}

class _TimetableTabState extends State<TimetableTab> {
  /// Suggested events the student unticked.
  final Set<String> _deselected = {};

  @override
  Widget build(BuildContext context) {
    final timetable = context.watch<PersonalizationState>().timetable;
    final events = context.watch<EventProvider>();
    final regs = context.watch<RegistrationProvider>();
    final loadError = events.error ?? regs.error;
    final hasPreferences = context.select<AuthProvider, bool>((a) =>
        (a.user?.interests.isNotEmpty ?? false) ||
        (a.user?.preferredCategories.isNotEmpty ?? false));

    final toAdd = <EventModel>[
      for (final e in timetable.entries)
        if (e.isRegistered || !_deselected.contains(e.event.id)) e.event,
    ];

    // Group entries by calendar day (entries are already sorted by time).
    final byDay = <DateTime, List<TimetableEntry>>{};
    for (final entry in timetable.entries) {
      byDay
          .putIfAbsent(AppFormat.dateOnly(entry.event.startTime), () => [])
          .add(entry);
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My Timetable', style: AppText.headline),
                      Text('Built from your interests and free time',
                          style: AppText.bodyMuted),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit interests and free time',
                  icon: const Icon(Icons.tune_rounded),
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.profileSetup),
                ),
              ],
            ),
          ),
          Expanded(
            child: events.isLoading || regs.isLoading
                ? const LoadingView()
                : loadError != null
                    ? ErrorState(message: ErrorMessages.from(loadError))
                    : timetable.entries.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: AppSpacing.xxl),
                              EmptyState(
                                icon: Icons.event_available_outlined,
                                title: hasPreferences
                                    ? 'Nothing to suggest yet'
                                    : 'Tell us what you like',
                                message: hasPreferences
                                    ? 'No upcoming events fit your free time without clashing. Add more time slots or check back later.'
                                    : 'Choose your interests and free time to get a personalised timetable.',
                                actionLabel: 'Edit interests and free time',
                                onAction: () => Navigator.pushNamed(
                                    context, AppRoutes.profileSetup),
                              ),
                              _SkippedSection(skipped: timetable.skipped),
                            ],
                          )
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
                            children: [
                              for (final day in byDay.entries) ...[
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: AppSpacing.md),
                                  child: Text(AppFormat.dayHeader(day.key),
                                      style: AppText.title),
                                ),
                                for (final entry in day.value)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: AppSpacing.md),
                                    child: _EntryTile(
                                      entry: entry,
                                      selected:
                                          !_deselected.contains(entry.event.id),
                                      onToggle: (v) => setState(() => v
                                          ? _deselected.remove(entry.event.id)
                                          : _deselected.add(entry.event.id)),
                                    ),
                                  ),
                              ],
                              _SkippedSection(skipped: timetable.skipped),
                            ],
                          ),
          ),
          if (toAdd.isNotEmpty)
            SizedBox(
              width: double.infinity,
              child: BottomActionBar(
                child: AddToCalendarButton(
                  events: toAdd,
                  variant: AppButtonVariant.primary,
                  label:
                      'Add ${toAdd.length} event${toAdd.length == 1 ? '' : 's'} to Google Calendar',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.selected,
    required this.onToggle,
  });

  final TimetableEntry entry;
  final bool selected;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final suggestion = entry.suggestion;
    final card = EventCard(
      event: entry.event,
      badge: suggestion == null
          ? StatusBadge.registration(RegistrationStatus.registered)
          : StatusBadge(
              label: '${AppFormat.percent(suggestion.score)} match - suggested',
              icon: Icons.recommend_outlined,
              color: AppColors.primaryDark,
            ),
      onTap: () => Navigator.pushNamed(context, AppRoutes.eventDetail,
          arguments: entry.event.id),
    );

    if (suggestion == null) return card;

    // Suggested events get a 48dp checkbox so they can be unticked.
    return Row(
      children: [
        Checkbox(
          value: selected,
          onChanged: (v) => onToggle(v ?? true),
          materialTapTargetSize: MaterialTapTargetSize.padded,
        ),
        Expanded(child: card),
      ],
    );
  }
}

class _SkippedSection extends StatelessWidget {
  const _SkippedSection({required this.skipped});

  final List<SkippedEvent> skipped;

  @override
  Widget build(BuildContext context) {
    if (skipped.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title:
            Text('Not suggested (${skipped.length})', style: AppText.subtitle),
        subtitle: Text('Why some events were left out', style: AppText.caption),
        children: [
          for (final s in skipped.take(10))
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(s.scored.event.title,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(s.reason),
              onTap: () => Navigator.pushNamed(context, AppRoutes.eventDetail,
                  arguments: s.scored.event.id),
            ),
        ],
      ),
    );
  }
}
