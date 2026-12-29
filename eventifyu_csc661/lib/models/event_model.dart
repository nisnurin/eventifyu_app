import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/firestore_converters.dart';
import '../core/utils/geo_utils.dart';

/// A campus event. Document: events/{eventId}.
/// Assumption: an event starts and ends on the same calendar day
/// (enforced by the organizer form).
class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.category,
    required this.organizerId,
    required this.venueName,
    required this.startTime,
    required this.endTime,
    required this.capacity,
    this.description = '',
    this.tags = const [],
    this.organizerName = '',
    this.latitude,
    this.longitude,
    this.registeredCount = 0,
    this.waitlistCount = 0,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final List<String> tags;
  final String organizerId;
  final String organizerName;
  final String venueName;
  final double? latitude;
  final double? longitude;
  final DateTime startTime;
  final DateTime endTime;
  final int capacity;
  final int registeredCount;
  final int waitlistCount;
  final String? imageUrl;

  Coordinates? get coordinates => (latitude != null && longitude != null)
      ? Coordinates(latitude!, longitude!)
      : null;

  bool get isFull => registeredCount >= capacity;
  int get spotsLeft => math.max(0, capacity - registeredCount);

  /// 0..1 - how full the event is (used as the popularity signal).
  double get fillRatio =>
      capacity <= 0 ? 0 : (registeredCount / capacity).clamp(0.0, 1.0);

  bool hasEnded(DateTime now) => endTime.isBefore(now);

  /// True if the two events clash. [buffer] adds a travel/rest gap.
  bool overlaps(EventModel other, {Duration buffer = Duration.zero}) =>
      startTime.isBefore(other.endTime.add(buffer)) &&
      other.startTime.isBefore(endTime.add(buffer));

  EventModel copyWith({
    String? title,
    String? description,
    String? category,
    List<String>? tags,
    String? venueName,
    double? latitude,
    double? longitude,
    DateTime? startTime,
    DateTime? endTime,
    int? capacity,
    String? imageUrl,
  }) =>
      EventModel(
        id: id,
        organizerId: organizerId,
        organizerName: organizerName,
        registeredCount: registeredCount,
        waitlistCount: waitlistCount,
        title: title ?? this.title,
        description: description ?? this.description,
        category: category ?? this.category,
        tags: tags ?? this.tags,
        venueName: venueName ?? this.venueName,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
        capacity: capacity ?? this.capacity,
        imageUrl: imageUrl ?? this.imageUrl,
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'category': category,
        'tags': tags,
        'organizerId': organizerId,
        'organizerName': organizerName,
        'venueName': venueName,
        'latitude': latitude,
        'longitude': longitude,
        'startTime': Timestamp.fromDate(startTime),
        'endTime': Timestamp.fromDate(endTime),
        'capacity': capacity,
        'registeredCount': registeredCount,
        'waitlistCount': waitlistCount,
        'imageUrl': imageUrl,
      };

  factory EventModel.fromMap(String id, Map<String, dynamic> m) => EventModel(
        id: id,
        title: FS.string(m['title'], 'Untitled event'),
        description: FS.string(m['description']),
        category: FS.string(m['category'], 'Club'),
        tags: FS.strings(m['tags']),
        organizerId: FS.string(m['organizerId']),
        organizerName: FS.string(m['organizerName']),
        venueName: FS.string(m['venueName']),
        latitude: FS.doubleOrNull(m['latitude']),
        longitude: FS.doubleOrNull(m['longitude']),
        startTime: FS.date(m['startTime']),
        endTime: FS.date(m['endTime']),
        capacity: FS.integer(m['capacity'], 0),
        registeredCount: FS.integer(m['registeredCount']),
        waitlistCount: FS.integer(m['waitlistCount']),
        imageUrl: m['imageUrl'] as String?,
      );

  factory EventModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      EventModel.fromMap(doc.id, doc.data() ?? const {});
}
