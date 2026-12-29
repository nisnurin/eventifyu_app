/// Weights and thresholds for the Weighted Scoring Algorithm.
///
/// Q&A: "Why these weights?"
/// - Interests are the strongest explicit signal the student gives us (0.40).
/// - Preferred categories are explicit but coarser (0.25).
/// - Participation history is implicit behaviour; weaker than what the student
///   says they want, but valuable once they have attended events (0.20).
/// - Proximity (GPS) is a tie-breaker for campus convenience (0.10).
/// - Popularity (fill rate) is a light social-proof signal (0.05).
/// The weights sum to 1.0 so the final score is always between 0 and 1.
/// They live here so they can be tuned (or A/B tested) without touching logic.
class ScoringWeights {
  ScoringWeights._();

  static const double interest = 0.40;
  static const double category = 0.25;
  static const double history = 0.20;
  static const double proximity = 0.10;
  static const double popularity = 0.05;
}

class ScoringConfig {
  ScoringConfig._();

  /// Number of matching interest keywords that gives a full interest score.
  static const int interestSaturation = 2;

  /// Beyond this distance the proximity score is 0 (campus scale).
  static const double maxProximityKm = 10;

  /// "Nearby" filter radius on the home screen.
  static const double nearbyRadiusKm = 5;

  /// Timetable: events scoring below this are never suggested.
  static const double minTimetableScore = 0.30;

  /// Timetable: minimum gap between two events (travel / rest time).
  static const Duration timetableBuffer = Duration(minutes: 15);

  /// Timetable: maximum suggested events.
  static const int timetableMaxEvents = 10;
}
