import 'package:eventifyu/algorithms/recommendation_engine.dart';
import 'package:eventifyu/algorithms/timetable_generator.dart';
import 'package:eventifyu/models/availability_slot.dart';
import 'package:eventifyu/models/event_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const generator = TimetableGenerator();

  // 7 Dec 2026 is a Monday.
  EventModel event(String id, int startH, int startM, int endH, int endM) =>
      EventModel(
        id: id,
        title: 'Event $id',
        category: 'Sports',
        organizerId: 'org',
        venueName: 'Dewan',
        startTime: DateTime(2026, 12, 7, startH, startM),
        endTime: DateTime(2026, 12, 7, endH, endM),
        capacity: 50,
      );

  ScoredEvent scored(EventModel e, double score) => ScoredEvent(
        event: e,
        score: score,
        breakdown: const ScoreBreakdown(popularity: 0),
        reasons: const [],
      );

  test('keeps the higher-ranked event when two overlap', () {
    final x = event('X', 10, 0, 12, 0);
    final y = event('Y', 11, 0, 13, 0);
    final result = generator.generate(
      ranked: [scored(x, 0.9), scored(y, 0.8)],
      availability: const [],
      registered: const [],
    );
    expect(result.suggested.map((s) => s.event.id), ['X']);
    expect(result.skipped.single.reason, contains('Clashes with'));
  });

  test('travel buffer: 5-minute gap is a clash, 30-minute gap is fine', () {
    final x = event('X', 10, 0, 12, 0);
    final tooClose = event('Z', 12, 5, 13, 0);
    final ok = event('W', 12, 30, 13, 30);
    final result = generator.generate(
      ranked: [scored(x, 0.9), scored(tooClose, 0.8), scored(ok, 0.7)],
      availability: const [],
      registered: const [],
    );
    expect(result.suggested.map((s) => s.event.id), ['X', 'W']);
  });

  test('already-registered events block suggestions and appear in entries', () {
    final fixed = event('R', 10, 0, 12, 0);
    final clash = event('C', 11, 0, 12, 0);
    final result = generator.generate(
      ranked: [scored(clash, 0.95)],
      availability: const [],
      registered: [fixed],
    );
    expect(result.suggested, isEmpty);
    expect(result.entries.single.isRegistered, isTrue);
  });

  test('events outside the free time slots are skipped', () {
    final morning = event('AM', 9, 0, 11, 0);
    final evening = event('PM', 18, 0, 20, 0);
    final result = generator.generate(
      ranked: [scored(morning, 0.9), scored(evening, 0.8)],
      // Monday 14:00 - 22:00 only
      availability: const [
        AvailabilitySlot(weekday: 1, startMinute: 14 * 60, endMinute: 22 * 60),
      ],
      registered: const [],
    );
    expect(result.suggested.map((s) => s.event.id), ['PM']);
    expect(result.skipped.single.reason, contains('available time slots'));
  });

  test('low-score events are not suggested', () {
    final low = event('L', 10, 0, 11, 0);
    final result = generator.generate(
      ranked: [scored(low, 0.1)],
      availability: const [],
      registered: const [],
    );
    expect(result.suggested, isEmpty);
  });

  test('final entries are sorted by start time', () {
    final late = event('late', 15, 0, 16, 0);
    final early = event('early', 9, 0, 10, 0);
    final result = generator.generate(
      ranked: [scored(late, 0.9), scored(early, 0.5)],
      availability: const [],
      registered: const [],
    );
    expect(result.entries.map((e) => e.event.id), ['early', 'late']);
  });
}
