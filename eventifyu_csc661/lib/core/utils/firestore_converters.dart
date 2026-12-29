import 'package:cloud_firestore/cloud_firestore.dart';

/// Small helpers so every model reads Firestore data the same (safe) way.
class FS {
  FS._();

  static DateTime date(dynamic v, [DateTime? fallback]) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
    return fallback ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  static DateTime? dateOrNull(dynamic v) => v == null ? null : date(v);

  static List<String> strings(dynamic v) =>
      v is Iterable ? v.map((e) => e.toString()).toList() : <String>[];

  static String string(dynamic v, [String fallback = '']) =>
      v == null ? fallback : v.toString();

  static int integer(dynamic v, [int fallback = 0]) =>
      v is num ? v.toInt() : fallback;

  static double? doubleOrNull(dynamic v) => v is num ? v.toDouble() : null;
}
