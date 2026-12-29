# EventifyU - CSC661

**Personalized Campus Event Recommendations and Smart Timetable Generation**
Group CDCS2704B2 - UiTM Terengganu - Flutter + Firebase + Provider

| Member | Student ID |
|---|---|
| Nurin Nisrina binti Syazwan Wirdani | 2024643144 |
| Adilah binti Na'am | 2024269304 |
| Nursyarika binti Ahmad Jais | 2024650922 |
| Naif Fudail bin Kamalulbahrin | 2024220206 |

## Read this first (honest status)

This code was written without a Flutter SDK available, so it has **not been compiled or run yet**.
The logic was reviewed carefully and the two algorithms have unit tests (with hand-calculated expected values), but you must:

1. Follow `docs/SETUP.md` (about 20 minutes: `flutter create`, `flutterfire configure`, enable Google sign-in, Calendar API).
2. Run `flutter pub get`, `flutter analyze`, `flutter test`.
3. Fix any small version-related warnings (package versions in `pubspec.yaml` are pinned to ranges I know; newer Flutter may show deprecation notes, e.g. `DropdownButtonFormField.value`).

## What is in the zip

```
lib/
  main.dart, app.dart, app_providers.dart   app start + dependency injection
  core/        theme tokens, constants, routes, errors, utils
  models/      AppUser, EventModel, Registration, AvailabilitySlot
  algorithms/  recommendation_engine.dart (Weighted Scoring), timetable_generator.dart
  services/    Firebase, GPS, Google Calendar, FCM/local notifications, QR token, PDF, CSV
  providers/   Provider (ChangeNotifier) state
  widgets/     reusable UI components
  screens/     root gate, onboarding, auth, student, organizer, shared
test/          unit tests for both algorithms
firestore.rules
DESIGN.md      design direction (colour reasons, type, shape, motion)
anti-slop/     audit 001 (findings) and fix report
docs/          ARCHITECTURE, UIUX_AUDIT, PROPOSAL_TRACEABILITY, QA_TALKING_POINTS, FIRESTORE_SCHEMA, SETUP, sample_events.json
```

## Proposal -> code (short version)

| Proposal item | Where |
|---|---|
| Provider (ChangeNotifier): event selection, recommendations, timetable, registration status | `providers/` |
| Weighted Scoring Algorithm | `algorithms/recommendation_engine.dart`, weights in `core/constants/scoring_config.dart` |
| Smart timetable (ranking + conflict check) | `algorithms/timetable_generator.dart` |
| GPS: nearby, distance, filter, show venue | `services/location_service.dart`, `providers/location_provider.dart`, Home "Nearby" chip, Event detail "Open in Google Maps" |
| Google Calendar API | `services/calendar_service.dart`, `widgets/add_to_calendar_button.dart` |
| Registration + waiting list | `services/registration_service.dart` (Firestore transactions) |
| QR attendance | `widgets/qr_ticket_card.dart`, `screens/organizer/scanner_screen.dart`, `core/utils/qr_payload.dart` |
| Organizer dashboard + certificates | `screens/organizer/`, `services/certificate_service.dart`, `services/report_export_service.dart` |
| Notifications | `services/notification_service.dart` |

Full table: `docs/PROPOSAL_TRACEABILITY.md`.
