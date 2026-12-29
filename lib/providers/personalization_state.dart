import '../algorithms/recommendation_engine.dart';
import '../algorithms/timetable_generator.dart';
import '../models/event_model.dart';
import '../models/registration.dart';
import 'auth_provider.dart';
import 'event_provider.dart';
import 'location_provider.dart';
import 'registration_provider.dart';

/// "Personalized recommendations" + "Smart timetable" state.
///
/// This is DERIVED state: an immutable snapshot recomputed by a ProxyProvider
/// whenever the profile, events, registrations or GPS change. So the
/// recommendations and timetable are always up to date and there is no manual
/// "refresh" bug to defend.
///
/// Q&A: "Why not a ChangeNotifier?" Nothing here is edited by the user; it is
/// a pure function of other state, so an immutable value is simpler and safer.
class PersonalizationState {
  const PersonalizationState({
    this.ranked = const [],
    this.timetable = TimetableResult.empty,
  });

  static const _engine = RecommendationEngine();
  static const _generator = TimetableGenerator();

  /// Upcoming events ranked by the Weighted Scoring Algorithm.
  final List<ScoredEvent> ranked;
  final TimetableResult timetable;

  factory PersonalizationState.compute({
    required AuthProvider auth,
    required EventProvider events,
    required RegistrationProvider registrations,
    required LocationProvider location,
  }) {
    final user = auth.user;
    if (user == null || !user.isStudent) return const PersonalizationState();

    final now = DateTime.now();

    // Events the student already holds a seat for (fixed timetable blocks).
    final registeredEvents = <EventModel>[
      for (final r in registrations.upcoming)
        if (r.status == RegistrationStatus.registered)
          if (events.byId(r.eventId) case final e?) e,
    ];

    // Do not recommend what the student already registered for / attended.
    final exclude = registrations.all
        .where((r) => r.isActive || r.status == RegistrationStatus.attended)
        .map((r) => r.eventId)
        .toSet();

    final ranked = _engine.rank(
      events: events.upcoming,
      user: user,
      history: registrations.all,
      now: now,
      userLocation: location.coordinates,
      excludeEventIds: exclude,
    );

    final timetable = _generator.generate(
      ranked: ranked,
      availability: user.availability,
      registered: registeredEvents,
    );

    return PersonalizationState(ranked: ranked, timetable: timetable);
  }
}
