import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import '../../models/event_model.dart';
import '../../models/registration.dart';
import '../../providers/event_provider.dart';
import '../../providers/organizer_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/bottom_action_bar.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_tile.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';

/// Per-event control room: live registration / attendance statistics,
/// attendee list, QR scanning, certificates and reports.
///
/// Thumb zone: "Scan attendance QR" (the action used most at the door) is the
/// big primary button at the bottom. Certificates / Export sit just above it.
class EventManageScreen extends StatefulWidget {
  const EventManageScreen({super.key, required this.eventId});

  final String eventId;

  @override
  State<EventManageScreen> createState() => _EventManageScreenState();
}

class _EventManageScreenState extends State<EventManageScreen> {
  // Created once so the Firestore listener is not recreated on every rebuild.
  late final Stream<List<Registration>> _attendees =
      context.read<OrganizerProvider>().watchAttendees(widget.eventId);

  List<Registration> _latest = const [];

  Future<void> _issueCertificates() async {
    final organizer = context.read<OrganizerProvider>();
    await runGuarded(() async {
      final n = await organizer.issueCertificates(widget.eventId);
      showSnack(n == 0
          ? 'No new attendees to certify.'
          : 'Certificates issued to $n student${n == 1 ? '' : 's'}.');
    });
  }

  Future<void> _export(EventModel event) async {
    final organizer = context.read<OrganizerProvider>();
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.table_chart_outlined),
              title: const Text('Export as CSV (spreadsheet)'),
              onTap: () => Navigator.pop(ctx, 'csv'),
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: const Text('Export as PDF (printable)'),
              onTap: () => Navigator.pop(ctx, 'pdf'),
            ),
          ],
        ),
      ),
    );
    if (choice == null) return;
    await runGuarded(() => choice == 'csv'
        ? organizer.exportCsv(event, _latest)
        : organizer.exportPdf(event, _latest));
  }

  @override
  Widget build(BuildContext context) {
    final event = context
        .select<EventProvider, EventModel?>((p) => p.byId(widget.eventId));
    final busy = context.select<OrganizerProvider, bool>((p) => p.isBusy);

    if (event == null) {
      return Scaffold(
        appBar: AppBar(),
        body:
            const EmptyState(icon: Icons.event_busy, title: 'Event not found'),
      );
    }

    final ended = event.hasEnded(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage event'),
        actions: [
          IconButton(
            tooltip: 'Edit event',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.eventForm,
                arguments: event.id),
          ),
        ],
      ),
      body: StreamBuilder<List<Registration>>(
        stream: _attendees,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const ErrorState(message: 'Could not load attendees.');
          }
          if (!snapshot.hasData) return const LoadingView();

          final all = snapshot.data!;
          _latest = all
              .where((r) => r.status != RegistrationStatus.cancelled)
              .toList();

          final registered = all
              .where((r) => r.status == RegistrationStatus.registered)
              .length;
          final waiting = all
              .where((r) => r.status == RegistrationStatus.waitlisted)
              .length;
          final attended =
              all.where((r) => r.status == RegistrationStatus.attended).length;
          final confirmed = registered + attended;
          final rate = confirmed == 0 ? 0.0 : attended / confirmed;

          final list = [..._latest]
            ..sort((a, b) => a.userName.compareTo(b.userName));

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title, style: AppText.title),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${AppFormat.date(event.startTime)}  -  ${AppFormat.timeRange(event.startTime, event.endTime)}',
                      style: AppText.bodyMuted,
                    ),
                    Text(event.venueName, style: AppText.bodyMuted),
                  ],
                ),
              ),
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
                      icon: Icons.how_to_reg_outlined,
                      label: 'Registered (of ${event.capacity})',
                      value: '$confirmed'),
                  StatTile(
                      icon: Icons.hourglass_top,
                      label: 'Waiting list',
                      value: '$waiting',
                      color: AppColors.warning),
                  StatTile(
                      icon: Icons.verified_outlined,
                      label: 'Attended',
                      value: '$attended',
                      color: AppColors.info),
                  StatTile(
                      icon: Icons.percent,
                      label: 'Attendance rate',
                      value: AppFormat.percent(rate),
                      color: AppColors.success),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader('Attendees', subtitle: '${list.length} students'),
              if (list.isEmpty)
                const EmptyState(
                  icon: Icons.groups_outlined,
                  title: 'No registrations yet',
                  message: 'Students will appear here as they register.',
                )
              else
                for (final r in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.userName, style: AppText.subtitle),
                                Text('${r.studentId}  -  ${r.faculty}',
                                    style: AppText.caption),
                              ],
                            ),
                          ),
                          StatusBadge.registration(r.status),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: AppSpacing.lg),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomActionBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Certificates',
                    icon: Icons.workspace_premium_outlined,
                    variant: AppButtonVariant.secondary,
                    isLoading: busy,
                    onPressed: _issueCertificates,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppButton(
                    label: 'Export',
                    icon: Icons.ios_share,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => _export(event),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: ended ? 'Event has ended' : 'Scan attendance QR',
              icon: Icons.qr_code_scanner,
              onPressed: ended
                  ? null
                  : () => Navigator.pushNamed(context, AppRoutes.scanner,
                      arguments: event.id),
            ),
          ],
        ),
      ),
    );
  }
}
