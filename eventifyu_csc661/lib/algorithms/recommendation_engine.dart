import '../core/constants/scoring_config.dart';
import '../core/utils/formatters.dart';
import '../core/utils/geo_utils.dart';
import '../models/app_user.dart';
import '../models/event_model.dart';
import '../models/registration.dart';

/// Per-criterion scores (each 0..1). `null` = criterion not usable for this
/// student (e.g. no history yet, GPS off) and is left out of the average.
class ScoreBreakdown {
  const ScoreBreakdown({
    this.interest,
    this.category,
    this.history,
    this.proximity,
    required this.popularity,
  });

  final double? interest;
  final double? category;
  final double? history;
  final double? proximity;
  final double popularity;
}

class ScoredEvent {
  const ScoredEvent({
    required this.event,
    required this.score,
    required this.breakdown,
    required this.reasons,
    this.distanceKm,
  });

  final EventModel event;

  /// Final weighted score, 0..1 (shown to the student as "% match").
  final double score;
  final ScoreBreakdown breakdown;

  /// Human-readable "Why recommended" lines (explainable recommendations).
  final List<String> reasons;
  final double? distanceKm;
}

/// Weighted Scoring Algorithm (CSC661 proposal, section "Core Processes" #2).
///
///   score = SUM(weight_i * criterion_i) / SUM(weight_i of usable criteria)
///
/// Criteria: interests (0.40), preferred category (0.25), participation
/// history (0.20), proximity (0.10), popularity (0.05).
///
/// Q&A talking points
/// - Why weighted scoring and not machine learning? A campus app has little
///   data (cold-start problem). Weighted scoring needs no training data,
///   works on day 1, is cheap on a phone and is fully explainable.
/// - Why renormalise? If a new student has no history, we must not punish every
///   event by 20%. We divide only by the weights we could actually evaluate.
/// - Pure Dart (no Flutter/Firebase) so it is unit-tested in test/.
class RecommendationEngine {
  const RecommendationEngine();

  List<ScoredEvent> rank({
    required List<EventModel> events,
    required AppUser user,
    required List<Registration> history,
    required DateTime now,
    Coordinates? userLocation,
    Set<String> excludeEventIds = const {},
  }) {
    final interests = user.interests.map((e) => e.toLowerCase()).toSet();
    final categories = user.preferredCategories.toSet();

    // Participation history: share of attended events per category.
    final attended =
        history.where((r) => r.status == RegistrationStatus.attended).toList();
    final categoryCounts = <String, int>{};
    for (final r in attended) {
      categoryCounts.update(r.eventCategory, (c) => c + 1, ifAbsent: () => 1);
    }

    final scored = <ScoredEvent>[];
    for (final event in events) {
      if (event.hasEnded(now) || excludeEventIds.contains(event.id)) continue;

      final reasons = <String>[];

      // Interest match saturates after a few matching keywords.
      double? interest;
      if (interests.isNotEmpty) {
        final keywords = {
          ...event.tags.map((t) => t.toLowerCase()),
          event.category.toLowerCase(),
        };
        final hits = keywords.intersection(interests);
        interest = (hits.length / ScoringConfig.interestSaturation)
            .clamp(0.0, 1.0);
        if (hits.isNotEmpty) {
          reasons.add('Matches your interest: ${hits.join(', ')}');
        }
      }

      // Preferred category: all or nothing.
      double? category;
      if (categories.isNotEmpty) {
        category = categories.contains(event.category) ? 1.0 : 0.0;
        if (category == 1.0) reasons.add('Preferred category: ${event.category}');
      }

      // Share of attended events that are in this category.
      double? historyScore;
      if (attended.isNotEmpty) {
        historyScore = (categoryCounts[event.category] ?? 0) / attended.length;
        if (historyScore > 0) {
          reasons.add('You often attend ${event.category} events');
        }
      }

      // Needs both GPS and a venue; otherwise left out of the average.
      double? proximity;
      double? distanceKm;
      final venue = event.coordinates;
      if (userLocation != null && venue != null) {
        distanceKm = GeoUtils.distanceKm(userLocation, venue);
        proximity =
            (1 - distanceKm / ScoringConfig.maxProximityKm).clamp(0.0, 1.0);
        if (proximity > 0.5) {
          reasons.add('Only ${AppFormat.distance(distanceKm)} away');
        }
      }

      // Fill rate as a light social-proof signal.
      final popularity = event.fillRatio;
      if (popularity >= 0.7) {
        reasons.add('Popular - ${AppFormat.percent(popularity)} full');
      }

      var weighted = 0.0;
      var totalWeight = 0.0;
      void add(double weight, double? value) {
        if (value == null) return;
        weighted += weight * value;
        totalWeight += weight;
      }

      add(ScoringWeights.interest, interest);
      add(ScoringWeights.category, category);
      add(ScoringWeights.history, historyScore);
      add(ScoringWeights.proximity, proximity);
      add(ScoringWeights.popularity, popularity);

      scored.add(
        ScoredEvent(
          event: event,
          score: totalWeight == 0 ? 0 : weighted / totalWeight,
          distanceKm: distanceKm,
          reasons: reasons,
          breakdown: ScoreBreakdown(
            interest: interest,
            category: category,
            history: historyScore,
            proximity: proximity,
            popularity: popularity,
          ),
        ),
      );
    }

    // Highest score first; earlier events win ties.
    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      return byScore != 0
          ? byScore
          : a.event.startTime.compareTo(b.event.startTime);
    });
    return scored;
  }
}
