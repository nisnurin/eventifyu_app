import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/organizer_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_chip.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/bottom_action_bar.dart';
import '../../widgets/section_header.dart';

/// Create / edit an event (one form, two modes - DRY).
/// [eventId] null = create.
///
/// Design notes
///  - Date + time use native pickers (same as CSC660 "interactive date & time
///    picker"); text cannot be mistyped.
///  - Tags use the SAME interest list students choose from, so the
///    recommendation algorithm matches exactly.
///  - Venue coordinates power "Nearby" and distance. "Use my current
///    location" saves organizers from typing latitude/longitude.
///  - Save is pinned to the bottom (thumb zone). Delete is at the very end of
///    the form, red, text-only, and confirmed.
class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, this.eventId});

  final String? eventId;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final EventModel? _existing;

  final _title = TextEditingController();
  final _description = TextEditingController();
  final _venue = TextEditingController();
  final _lat = TextEditingController();
  final _lng = TextEditingController();
  final _capacity = TextEditingController();
  final _imageUrl = TextEditingController();
  final _dateText = TextEditingController();
  final _startText = TextEditingController();
  final _endText = TextEditingController();

  String _category = EventCategories.list.first;
  List<String> _tags = [];
  DateTime? _date;
  TimeOfDay? _start;
  TimeOfDay? _end;

  bool get _isEdit => _existing != null;

  @override
  void initState() {
    super.initState();
    _existing = widget.eventId == null
        ? null
        : context.read<EventProvider>().byId(widget.eventId!);

    final e = _existing;
    if (e != null) {
      _title.text = e.title;
      _description.text = e.description;
      _venue.text = e.venueName;
      _lat.text = e.latitude?.toString() ?? '';
      _lng.text = e.longitude?.toString() ?? '';
      _capacity.text = '${e.capacity}';
      _imageUrl.text = e.imageUrl ?? '';
      _category = e.category;
      _tags = [...e.tags];
      _date = AppFormat.dateOnly(e.startTime);
      _start = TimeOfDay.fromDateTime(e.startTime);
      _end = TimeOfDay.fromDateTime(e.endTime);
      _syncPickerText();
    }
  }

  @override
  void dispose() {
    for (final c in [
      _title,
      _description,
      _venue,
      _lat,
      _lng,
      _capacity,
      _imageUrl,
      _dateText,
      _startText,
      _endText,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncPickerText() {
    _dateText.text = _date == null ? '' : AppFormat.date(_date!);
    _startText.text = _start?.format(context) ?? '';
    _endText.text = _end?.format(context) ?? '';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: _isEdit ? DateTime(now.year - 1) : now,
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _syncPickerText();
    });
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime:
          (isStart ? _start : _end) ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked == null) return;
    setState(() {
      isStart ? _start = picked : _end = picked;
      _syncPickerText();
    });
  }

  Future<void> _useCurrentLocation() async {
    final location = context.read<LocationProvider>();
    final ok = await runGuarded(location.refresh);
    final c = location.coordinates;
    if (!ok || c == null) return;
    setState(() {
      _lat.text = c.lat.toStringAsFixed(6);
      _lng.text = c.lng.toStringAsFixed(6);
    });
    showSnack('Venue location set to where you are now');
  }

  String? _coordinateValidator(String? v, double min, double max) {
    final n = double.tryParse((v ?? '').trim());
    if (n == null) return 'Required';
    return (n < min || n > max) ? 'Out of range' : null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_date == null || _start == null || _end == null) {
      showSnack('Please choose the date, start time and end time.',
          isError: true);
      return;
    }

    final start = DateTime(
        _date!.year, _date!.month, _date!.day, _start!.hour, _start!.minute);
    final end = DateTime(
        _date!.year, _date!.month, _date!.day, _end!.hour, _end!.minute);
    if (!end.isAfter(start)) {
      showSnack('End time must be after the start time.', isError: true);
      return;
    }
    if (!_isEdit && start.isBefore(DateTime.now())) {
      showSnack('The event must start in the future.', isError: true);
      return;
    }

    final capacity = int.parse(_capacity.text.trim());
    if (_isEdit && capacity < _existing!.registeredCount) {
      showSnack(
        'Capacity cannot be lower than the ${_existing.registeredCount} seats already taken.',
        isError: true,
      );
      return;
    }

    final user = context.read<AuthProvider>().user!;
    final organizer = context.read<OrganizerProvider>();
    final navigator = Navigator.of(context);

    final base = _existing ??
        EventModel(
          id: '',
          title: '',
          category: _category,
          organizerId: user.uid,
          organizerName: user.displayName,
          venueName: '',
          startTime: start,
          endTime: end,
          capacity: capacity,
        );

    final event = base.copyWith(
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category,
      tags: _tags,
      venueName: _venue.text.trim(),
      latitude: double.parse(_lat.text.trim()),
      longitude: double.parse(_lng.text.trim()),
      startTime: start,
      endTime: end,
      capacity: capacity,
      imageUrl: _imageUrl.text.trim().isEmpty ? null : _imageUrl.text.trim(),
    );

    final ok = await runGuarded(
      () => organizer.saveEvent(event),
      successMessage: _isEdit ? 'Event updated' : 'Event published',
    );
    if (ok) navigator.pop();
  }

  Future<void> _delete() async {
    final organizer = context.read<OrganizerProvider>();
    final navigator = Navigator.of(context);
    final confirmed = await confirmDialog(
      context,
      title: 'Delete this event?',
      message:
          'All registrations for "${_existing!.title}" will lose their event page. This cannot be undone.',
      confirmLabel: 'Delete event',
      isDestructive: true,
    );
    if (!confirmed) return;
    final ok = await runGuarded(
      () => organizer.deleteEvent(_existing.id),
      successMessage: 'Event deleted',
    );
    if (ok) navigator.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<OrganizerProvider, bool>((p) => p.isBusy);
    final locating = context.select<LocationProvider, bool>(
        (p) => p.status == LocationStatus.loading);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit event' : 'Create event')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const SectionHeader('Basics'),
            AppTextField(
              label: 'Event title',
              controller: _title,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.required(v, 'Title'),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Description',
              controller: _description,
              maxLines: 4,
              hint: 'What will happen? Who should come?',
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Category', style: AppText.subtitle.copyWith(fontSize: 13)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final c in EventCategories.list)
                  AppChip(
                    label: c,
                    icon: EventCategories.iconFor(c),
                    selected: _category == c,
                    onTap: () => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader('Topics',
                subtitle:
                    'Students with these interests will see this event first'),
            MultiChipSelector(
              options: Interests.list,
              selected: _tags,
              onChanged: (v) => setState(() => _tags = v),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader('When'),
            AppTextField(
              label: 'Date',
              controller: _dateText,
              readOnly: true,
              prefixIcon: Icons.calendar_today_outlined,
              onTap: _pickDate,
              validator: (v) => Validators.required(v, 'Date'),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Starts',
                    controller: _startText,
                    readOnly: true,
                    prefixIcon: Icons.schedule,
                    onTap: () => _pickTime(isStart: true),
                    validator: (v) => Validators.required(v, 'Start'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    label: 'Ends',
                    controller: _endText,
                    readOnly: true,
                    prefixIcon: Icons.schedule,
                    onTap: () => _pickTime(isStart: false),
                    validator: (v) => Validators.required(v, 'End'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader('Where'),
            AppTextField(
              label: 'Venue name',
              controller: _venue,
              prefixIcon: Icons.place_outlined,
              validator: (v) => Validators.required(v, 'Venue'),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Use my current location for the venue',
              icon: Icons.my_location,
              variant: AppButtonVariant.secondary,
              isLoading: locating,
              onPressed: _useCurrentLocation,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Latitude',
                    controller: _lat,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: true),
                    validator: (v) => _coordinateValidator(v, -90, 90),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    label: 'Longitude',
                    controller: _lng,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: true),
                    validator: (v) => _coordinateValidator(v, -180, 180),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader('Seats and picture'),
            AppTextField(
              label: 'Capacity',
              controller: _capacity,
              keyboardType: TextInputType.number,
              hint: 'Extra students join the waiting list',
              validator: (v) => Validators.positiveInt(v, 'Capacity'),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Image URL (optional)',
              controller: _imageUrl,
              keyboardType: TextInputType.url,
            ),
            if (_isEdit) ...[
              const SizedBox(height: AppSpacing.xxl),
              Center(
                child: AppButton(
                  label: 'Delete event',
                  icon: Icons.delete_outline,
                  variant: AppButtonVariant.danger,
                  expand: false,
                  onPressed: _delete,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: AppButton(
          label: _isEdit ? 'Save changes' : 'Publish event',
          isLoading: busy,
          onPressed: _save,
        ),
      ),
    );
  }
}
