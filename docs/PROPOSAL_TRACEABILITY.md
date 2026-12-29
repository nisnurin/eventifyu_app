# Proposal traceability

Every line of the CSC661 proposal and where it is implemented.

## Main features

| Proposal feature | Implemented in |
|---|---|
| Personalized recommendations (interests + participation history) | `algorithms/recommendation_engine.dart`; shown in `home_tab.dart` (carousel) and `event_detail_screen.dart` ("Why we recommend this") |
| Smart timetable that avoids overlaps | `algorithms/timetable_generator.dart`; shown in `timetable_tab.dart` |
| Google Calendar integration | `services/calendar_service.dart`, `widgets/add_to_calendar_button.dart` (Event detail, My ticket, Timetable) |
| Event registration + waiting lists | `services/registration_service.dart` (`register`, `cancel`, `_promoteNextWaitlisted`) |
| QR code attendance | Student: `widgets/qr_ticket_card.dart`; organizer: `screens/organizer/scanner_screen.dart`; rules: `RegistrationService.checkIn` |
| Organizer dashboard | `screens/organizer/dashboard_tab.dart`, `event_manage_screen.dart`, `event_form_screen.dart` |
| Digital certificates | `services/certificate_service.dart`, issued via `RegistrationService.issueCertificates`, downloaded in `registration_detail_screen.dart` / `certificates_screen.dart` |
| Notifications for upcoming events | `services/notification_service.dart` (local reminder 1 h before; FCM token saved, foreground FCM shown) |

## CSC660 technologies (kept)

| Technology | Where |
|---|---|
| Flutter + Dart | whole app |
| Firebase Authentication | `services/auth_service.dart` (email + Google) |
| Cloud Firestore | `services/*_service.dart`, `firestore.rules` |
| FCM + Flutter Local Notifications | `services/notification_service.dart` |
| QR generation + scanning | `qr_flutter`, `mobile_scanner` |
| PDF + CSV export | `certificate_service.dart`, `report_export_service.dart` |

## CSC661 technologies and methods

| Item | Implemented in |
|---|---|
| Provider (ChangeNotifier): event selection | `providers/event_provider.dart` |
| Provider: personalized recommendations | `providers/personalization_state.dart` (`ranked`) |
| Provider: smart timetable | `providers/personalization_state.dart` (`timetable`) |
| Provider: registration status | `providers/registration_provider.dart` |
| GPS: nearby campus events | Home "Nearby" chip -> `EventProvider.filtered(origin)` |
| GPS: event distance information | `LocationProvider.distanceKmTo`, shown on `EventCard` and Event detail |
| GPS: filter events by location | `ScoringConfig.nearbyRadiusKm` (5 km) in `EventProvider.filtered` |
| GPS: show venue location | "Open in Google Maps" -> `LocationService.openInMaps` |
| Weighted Scoring Algorithm | `recommendation_engine.dart` |
| Event ranking + schedule-conflict checking | `timetable_generator.dart` (`overlaps` + buffer) |
| Google Calendar API | `calendar_service.dart` |

## Core processes

| Process | Implemented in |
|---|---|
| 1. User profile setup (interests, categories, time slots, stored preferences + history) | `profile_setup_screen.dart`, `AppUser`, `AvailabilitySlot`; history = attended registrations |
| 2. Recommendation + timetable | see above; the "checks availability" step = `_fitsAvailability` |
| 3. Registration, waiting list, QR attendance | `registration_service.dart` |
| 4. Certificates after attendance; organizer stats | `issueCertificates`, `event_manage_screen.dart` stat tiles |

## Explicitly out of scope (per proposal)

Monetization (customized university versions) is a future plan and not implemented.
