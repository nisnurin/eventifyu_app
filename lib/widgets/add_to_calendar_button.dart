import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/utils/feedback.dart';
import '../models/event_model.dart';
import '../providers/calendar_provider.dart';
import 'app_button.dart';

/// "Add to Google Calendar" - used on Event detail, Registration detail and
/// the Timetable (one widget, one behaviour, one success message).
class AddToCalendarButton extends StatelessWidget {
  const AddToCalendarButton({
    super.key,
    required this.events,
    this.label,
    this.variant = AppButtonVariant.secondary,
  });

  final List<EventModel> events;
  final String? label;
  final AppButtonVariant variant;

  Future<void> _add(BuildContext context) async {
    final provider = context.read<CalendarProvider>();
    await runGuarded(() async {
      final r = await provider.addEvents(events);
      if (r.added == 0) {
        showSnack('Already in your Google Calendar');
      } else if (r.alreadyThere == 0) {
        showSnack(
            'Added ${r.added} event${r.added == 1 ? '' : 's'} to Google Calendar');
      } else {
        showSnack('Added ${r.added}, ${r.alreadyThere} were already there');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<CalendarProvider, bool>((p) => p.isBusy);
    return AppButton(
      label: label ?? 'Add to Google Calendar',
      icon: Icons.calendar_month_outlined,
      variant: variant,
      isLoading: busy,
      onPressed: events.isEmpty ? null : () => _add(context),
    );
  }
}
