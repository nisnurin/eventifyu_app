import 'package:eventifyu/algorithms/recommendation_engine.dart';
import 'package:eventifyu/core/utils/geo_utils.dart';
import 'package:eventifyu/models/app_user.dart';
import 'package:eventifyu/models/event_model.dart';
import 'package:eventifyu/models/registration.dart';
import 'package:flutter_test/flutter_test.dart';

/// Run with: flutter test
/// These tests double as worked examples you can show the lecturer.
void main() {
  final now = DateTime(2026, 12, 4, 9);
  const engine = RecommendationEngine();

  EventModel event(
    String id, {
    String category = 'Sports',
    List<String> tags = const [],
    int registered = 0,
    double? lat,
    double? lng,
    DateTime? start,
  }) {
    final s = start ?? DateTime(2026, 12, 10, 10);
    return EventModel(
      id: id,
      title: 'Event $id',
      category: category,
      tags: tags,
      organizerId: 'org',
      venueName: 'Dewan',
      startTime: s,
      endTime: s.add(const Duration(hours: 2)),
      capacity: 100,
      registeredCount: registered,
      latitude: lat,
      longitude: lng,
    );
  }

  const user = AppUser(
    uid: 'u1',
    email: 'a@b.com',
    interests: ['Football', 'Coding'],
    preferredCategories: ['Sports'],
  );

  test('worked example: interest 0.5, category 1.0, popularity 0', () {
    // weighted = 0.40*0.5 + 0.25*1.0 + 0.05*0 = 0.45
    // usable weights = 0.40 + 0.25 + 0.05 = 0.70  (no history, no GPS)
    // score = 0.45 / 0.70 = 0.642857...
    final ranked = engine.rank(
      events: [event('A', tags: ['Football', 'Futsal'])],
      user: user,
      history: const [],
      now: now,
    );
    expect(ranked.single.score, closeTo(0.45 / 0.70, 1e-9));
    expect(ranked.single.reasons.first, contains('football'));
  });

  test('events are sorted from best to worst score', () {
    final ranked = engine.rank(
      events: [
        event('music', category: 'Music'),
        event('football', tags: ['Football', 'Coding']),
      ],
      user: user,
      history: const [],
      now: now,
    );
    expect(ranked.first.event.id, 'football');
    expect(ranked.last.score, lessThan(ranked.first.score));
  });

  test('cold start: no preferences -> only popularity is used (renormalised)',
      () {
    const blank = AppUser(uid: 'u2', email: 'x@y.com');
    final ranked = engine.rank(
      events: [event('A', registered: 50)],
      user: blank,
      history: const [],
      now: now,
    );
    expect(ranked.single.score, closeTo(0.5, 1e-9));
  });

  test('ended events and excluded events are never recommended', () {
    final ranked = engine.rank(
      events: [
        event('past', start: DateTime(2026, 12, 1, 10)),
        event('registered'),
        event('ok'),
      ],
      user: user,
      history: const [],
      now: now,
      excludeEventIds: {'registered'},
    );
    expect(ranked.map((e) => e.event.id), ['ok']);
  });

  test('proximity: venue at the student location scores full proximity', () {
    final ranked = engine.rank(
      events: [event('near', lat: 4.76, lng: 103.42)],
      user: user,
      history: const [],
      now: now,
      userLocation: const Coordinates(4.76, 103.42),
    );
    expect(ranked.single.breakdown.proximity, closeTo(1.0, 1e-9));
    expect(ranked.single.distanceKm, closeTo(0, 1e-6));
  });

  test('history: attending Sports before boosts Sports events', () {
    final past = Registration(
      id: 'e0_u1',
      eventId: 'e0',
      userId: 'u1',
      status: RegistrationStatus.attended,
      qrToken: 't',
      createdAt: DateTime(2026, 11, 1),
      userName: 'A',
      studentId: '2024643144',
      faculty: 'FSKM',
      eventTitle: 'Old',
      eventCategory: 'Sports',
      eventStart: DateTime(2026, 11, 2),
      eventEnd: DateTime(2026, 11, 2, 12),
      eventVenue: 'x',
      organizerName: 'y',
    );
    final ranked = engine.rank(
      events: [event('S'), event('M', category: 'Music')],
      user: user,
      history: [past],
      now: now,
    );
    expect(ranked.first.event.id, 'S');
    expect(ranked.first.breakdown.history, 1.0);
    expect(ranked.last.breakdown.history, 0.0);
  });
}
