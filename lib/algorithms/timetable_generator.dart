import '../core/constants/scoring_config.dart';
import '../models/availability_slot.dart';
import '../models/event_model.dart';
import 'recommendation_engine.dart';

/// One row of the timetable: either an event the student already registered
/// for (fixed) or a suggested one.
class TimetableEntry {
  const TimetableEntry({required this.event, this.suggestion});

  final EventModel event;

  /// null => already registered (fixed block).
  final ScoredEvent? suggestion;

  bool get isRegistered => suggestion == null;
}

class SkippedEvent {
  const SkippedEvent({required this.scored, required this.reason});

  final ScoredEvent scored;
  final String reason;
}

class TimetableResult {
  const TimetableResult({
    required this.entries,
    required this.suggested,
    required this.skipped,
  });

  static const empty =
      TimetableResult(entries: [], suggested: [], skipped: []);

  /// Registered + suggested, sorted by start time.
  final List<TimetableEntry> entries;
  final List<ScoredEvent> suggested;
  final List<SkippedEvent> skipped;
}

/// Smart Timetable Generation = event ranking + schedule-conflict checking.
///
/// Greedy by rank. Events the student already registered for are fixed. Each
/// ranked event is accepted only if its score reaches minScore, it fits a free
/// time slot, and it does not overlap (plus a travel buffer) any accepted or
/// fixed event. Rejected events keep their reason so the UI can show it.
///
/// Q&A talking points
/// - Why greedy? The proposal says "prioritise highly ranked events that do
///   not overlap". Greedy is O(n*k), simple and explainable. Weighted interval
///   scheduling (dynamic programming) would maximise the TOTAL score, but a
///   student mostly cares that their top choices are kept - listed as future work.
/// - Why a buffer? Two events 0 minutes apart are not realistically attendable.
class TimetableGenerator {
  const TimetableGenerator();

  TimetableResult generate({
    required List<ScoredEvent> ranked,
    required List<AvailabilitySlot> availability,
    required List<EventModel> registered,
    double minScore = ScoringConfig.minTimetableScore,
    Duration buffer = ScoringConfig.timetableBuffer,
    int maxEvents = ScoringConfig.timetableMaxEvents,
  }) {
    final blocked = <EventModel>[...registered];
    final accepted = <ScoredEvent>[];
    final skipped = <SkippedEvent>[];

    for (final candidate in ranked) {
      final event = candidate.event;

      if (candidate.score < minScore) {
        skipped.add(SkippedEvent(
            scored: candidate, reason: 'Low match with your interests'));
        continue;
      }
      if (accepted.length >= maxEvents) {
        skipped.add(SkippedEvent(
            scored: candidate, reason: 'Timetable is already full'));
        continue;
      }
      if (!_fitsAvailability(event, availability)) {
        skipped.add(SkippedEvent(
            scored: candidate, reason: 'Outside your available time slots'));
        continue;
      }
      final clash = _firstClash(event, blocked, buffer);
      if (clash != null) {
        skipped.add(SkippedEvent(
            scored: candidate, reason: 'Clashes with "${clash.title}"'));
        continue;
      }

      accepted.add(candidate);
      blocked.add(event);
    }

    final entries = <TimetableEntry>[
      ...registered.map((e) => TimetableEntry(event: e)),
      ...accepted.map((s) => TimetableEntry(event: s.event, suggestion: s)),
    ]..sort((a, b) => a.event.startTime.compareTo(b.event.startTime));

    return TimetableResult(
      entries: entries,
      suggested: accepted,
      skipped: skipped,
    );
  }

  /// Empty availability list = free any time.
  bool _fitsAvailability(EventModel e, List<AvailabilitySlot> slots) =>
      slots.isEmpty || slots.any((s) => s.contains(e.startTime, e.endTime));

  EventModel? _firstClash(
      EventModel e, List<EventModel> blocked, Duration buffer) {
    for (final b in blocked) {
      if (b.id != e.id && e.overlaps(b, buffer: buffer)) return b;
    }
    return null;
  }
}
