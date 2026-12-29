import '../core/utils/formatters.dart';

/// A recurring weekly free-time window, e.g. "Mon 14:00-18:00".
/// The timetable only suggests events that fit inside one of these.
/// An empty list means "free any time".
class AvailabilitySlot {
  const AvailabilitySlot({
    required this.weekday,
    required this.startMinute,
    required this.endMinute,
  });

  /// 1 = Monday ... 7 = Sunday (matches DateTime.weekday).
  final int weekday;
  final int startMinute;
  final int endMinute;

  /// True if [start]..[end] (same calendar day) fits inside this slot.
  bool contains(DateTime start, DateTime end) {
    if (start.weekday != weekday) return false;
    final s = start.hour * 60 + start.minute;
    final e = end.hour * 60 + end.minute;
    return s >= startMinute && e <= endMinute && e >= s;
  }

  String get label =>
      '${AppFormat.weekday(weekday)} ${AppFormat.minutes(startMinute)}-${AppFormat.minutes(endMinute)}';

  Map<String, dynamic> toMap() => {
        'weekday': weekday,
        'startMinute': startMinute,
        'endMinute': endMinute,
      };

  factory AvailabilitySlot.fromMap(Map<String, dynamic> m) => AvailabilitySlot(
        weekday: (m['weekday'] as num?)?.toInt() ?? 1,
        startMinute: (m['startMinute'] as num?)?.toInt() ?? 0,
        endMinute: (m['endMinute'] as num?)?.toInt() ?? 1440,
      );

  @override
  bool operator ==(Object other) =>
      other is AvailabilitySlot &&
      other.weekday == weekday &&
      other.startMinute == startMinute &&
      other.endMinute == endMinute;

  @override
  int get hashCode => Object.hash(weekday, startMinute, endMinute);
}
