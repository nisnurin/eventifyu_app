import 'package:intl/intl.dart';

/// All date / time / distance formatting in one place (DRY).
class AppFormat {
  AppFormat._();

  static final DateFormat _date = DateFormat('d MMM yyyy');
  static final DateFormat _time = DateFormat('h:mm a');
  static final DateFormat _day = DateFormat('EEEE, d MMM');
  static final DateFormat _month = DateFormat('MMM');

  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static String date(DateTime d) => _date.format(d);
  static String time(DateTime d) => _time.format(d);
  static String timeRange(DateTime s, DateTime e) => '${time(s)} - ${time(e)}';
  static String dayHeader(DateTime d) => _day.format(d);
  static String monthShort(DateTime d) => _month.format(d);

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// 1 = Monday ... 7 = Sunday (same as DateTime.weekday).
  static String weekday(int w) => _weekdays[(w - 1).clamp(0, 6)];

  static String minutes(int minutesFromMidnight) {
    final h = (minutesFromMidnight ~/ 60).toString().padLeft(2, '0');
    final m = (minutesFromMidnight % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String distance(double km) =>
      km < 1 ? '${(km * 1000).round()} m' : '${km.toStringAsFixed(1)} km';

  static String percent(double v) => '${(v * 100).round()}%';
}
