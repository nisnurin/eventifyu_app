# EventifyU (CSC661) - full project summary

Personalized Campus Event Recommendations and Smart Timetable Generation.
Group CDCS2704B2, UiTM Terengganu. Flutter + Dart, Firebase, Provider.

Status you must know: the code has **not been compiled or run** (no Flutter SDK was available when it was written). Setup and a 13-step manual test script are in `docs/SETUP.md`. The two algorithms have 12 unit tests with hand-calculated expected values, also not yet executed.

---

## 1. What the app is

A mobile app with two roles.

* **Student:** sets interests, preferred categories and free time once. The app then recommends events, builds a clash-free timetable, lets the student register (or join a waiting list), shows a QR ticket for attendance, sends reminders, adds events to Google Calendar and gives a PDF certificate after attendance.
* **Organizer:** creates and edits events, sees live registration and attendance statistics, scans student QR codes at the door, issues certificates and exports attendance reports (CSV or PDF).

**Problem solved (from the proposal):** event news is spread over many platforms, so students miss suitable events and clash their schedules; organizers handle registration, attendance and certificates by hand.

### Size
82 Dart files in `lib/` plus 2 test files, about 7,800 lines.

| Layer | Folder | Files | Lines |
|---|---|---|---|
| Core (theme, constants, utils, errors, routes) | `lib/core` | 15 | 746 |
| Models | `lib/models` | 4 | 485 |
| Algorithms | `lib/algorithms` | 2 | 300 |
| Services | `lib/services` | 10 | 801 |
| Providers (state) | `lib/providers` | 8 | 621 |
| Reusable widgets | `lib/widgets` | 17 | 1,251 |
| Screens | `lib/screens` | 22 | 3,245 |
| App wiring | `main.dart`, `app.dart`, `app_providers.dart`, `firebase_options.dart` | 4 | - |

---

## 2. Technologies

### 2.1 From CSC660 (kept)
| Need | Technology | Package |
|---|---|---|
| Framework / language | Flutter, Dart (SDK 3.4+) | - |
| Login | Firebase Authentication (email/password and Google) | `firebase_auth`, `google_sign_in` |
| Database | Cloud Firestore (real-time streams) | `cloud_firestore` |
| Push | Firebase Cloud Messaging | `firebase_messaging` |
| Local reminders | Flutter Local Notifications | `flutter_local_notifications`, `timezone`, `flutter_timezone` |
| QR show | QR generation | `qr_flutter` |
| QR scan | Camera scanner | `mobile_scanner` |
| Certificates / reports | PDF | `pdf`, `printing` |
| Reports | CSV, share sheet, temp files | `csv`, `share_plus`, `path_provider` |

### 2.2 New in CSC661 (from the proposal)
| Proposal item | Implementation |
|---|---|
| State management: Provider (ChangeNotifier) | `provider` package, 7 ChangeNotifiers plus 1 derived state |
| Device sensor: GPS and location services | `geolocator` (position), `url_launcher` (open Google Maps) |
| Personalized recommendation | Weighted Scoring Algorithm (own code, pure Dart) |
| Smart timetable | Event ranking + schedule-conflict checking (own code, pure Dart) |
| Calendar integration | Google Calendar API v3: `googleapis`, `extension_google_sign_in_as_googleapis_auth` |

### 2.3 Supporting packages
`google_fonts` (Inter), `intl` (dates), `shared_preferences` (onboarding flag), `flutter_lints`, `flutter_test`.

---

## 3. Architecture

### 3.1 Style
Layered architecture with Provider, same four ideas as CSC660 (view, controller, cloud model, device layer) but with the folders made explicit and a pure-logic algorithm layer added.

```
screens/ + widgets/         VIEW         draws the UI, never touches Firebase
        | watch / read
providers/                  STATE        Provider (ChangeNotifier) + derived state
        | calls
services/                   DATA/DEVICE  Firebase, GPS, Google Calendar, FCM, PDF, CSV
algorithms/                 LOGIC        pure Dart, unit-tested
models/  core/              shared types, tokens, constants, utilities
```
**Rule:** a screen imports a provider, never a service or Firebase. To change the database you edit only `services/`.

### 3.2 Folder structure
```
lib/
  main.dart                 Firebase init, FCM background handler, notification init, runApp
  app.dart                  MaterialApp (theme, global snackbar key, routes)
  app_providers.dart        the single place where services and providers are wired
  firebase_options.dart     placeholder, replaced by `flutterfire configure`
  core/
    theme/                  app_colors, app_spacing (spacing, radius, sizes, motion), app_text_styles, app_theme
    constants/              app_constants (collections, roles, categories, interests, faculties, config), scoring_config
    errors/                 app_exception, error_messages
    utils/                  formatters, validators, geo_utils, qr_payload, firestore_converters, feedback
    routes.dart             named routes for pushed screens
  models/                   app_user, event_model, registration, availability_slot
  algorithms/               recommendation_engine, timetable_generator
  services/                 auth, user, event, registration, location, calendar, notification,
                            certificate, report_export, local_prefs
  providers/                auth, event, registration, location, calendar, organizer,
                            personalization_state, user_scoped_notifier
  widgets/                  17 reusable components (see section 7)
  screens/                  root, onboarding, auth, student, organizer, shared
test/                       recommendation_engine_test, timetable_generator_test
firestore.rules             security rules
DESIGN.md                   design direction and colour reasons
docs/                       architecture, UI/UX audit, Q&A, schema, setup, traceability, this summary
anti-slop/                  audit 001 and fix report
```

### 3.3 Dependency injection and wiring (`app_providers.dart`)
1. Stateless services are created once with `Provider`.
2. `AuthProvider` and the others are `ChangeNotifierProvider`.
3. `EventProvider` and `RegistrationProvider` are `ChangeNotifierProxyProvider`s that depend on `AuthProvider` so their Firestore streams restart when the signed-in user changes and stop on sign-out.
4. `PersonalizationState` is a `ProxyProvider4` over Auth, Events, Registrations and Location.

### 3.4 Navigation: a declarative auth gate
`AppRoot` chooses the root screen from state only:

| State | Screen |
|---|---|
| splash timer (1.5 s) not done or auth loading | Splash |
| signed out, onboarding not seen | Onboarding |
| signed out | Sign in / Sign up (`AuthFlowScreen`) |
| organizer | OrganizerShell |
| student without profile setup | ProfileSetupScreen (first-time mode) |
| student | StudentShell |

Because login is not a pushed route, the back button never returns to a login screen and sign-out returns to sign-in automatically. Other screens (event detail, confirm, ticket, forms, scanner, certificates, manage) are pushed with named routes that pass only an ID string, so each screen reads fresh data from its provider.

### 3.5 Example data flow: registering
Event detail, Register, Confirm screen, `RegistrationProvider.register` (profile gate) calls `RegistrationService.register` (Firestore transaction), streams update the providers, `PersonalizationState` recomputes, Home, Timetable and My Events refresh, a local reminder is scheduled.

---

## 4. Pages and features (every screen)

### 4.1 Splash (`root/splash_screen.dart`)
Off-white canvas, orange logo tile with "EventifyU" wordmark, orange spinner at the bottom (Evenro template). Shown for at least 1.5 seconds (CSC660 rule: under 2 s) and while Firebase restores the session.

### 4.2 Onboarding (`onboarding/onboarding_screen.dart`)
* Evenro layout: illustration area on top, orange rounded panel at the bottom with the title and copy for 2 swipeable pages ("Events picked for you", "A timetable without clashes").
* Animated page dots, **Next** then **Create my account** button, "Already have an account? Sign In" and **Skip** in the panel.
* Remembers it was seen (`shared_preferences`), so it appears only on first launch.

### 4.3 Sign in (`auth/sign_in_screen.dart`)
Email and password with visible labels, icons and password show/hide; validators (email format, min 6 characters); **Sign In** with spinner; **Forgot password?** sends a real reset email (asks for the email first); **Sign in with Google**; link to Sign Up. Errors become plain sentences (wrong password, no network, too many attempts). Role is read from the profile, so no role toggle is needed.

### 4.4 Sign up (`auth/sign_up_screen.dart`)
Student / Organizer toggle (Figma segmented control), full name, email, password; **Create account**; **Sign up with Google** (uses the chosen role for a new account); link back to sign in. Shares the layout `auth_scaffold.dart` with Sign in.

### 4.5 Profile setup (`student/profile_setup_screen.dart`)
CSC661 core process 1. Two modes: first-time (no back button, after sign-up) and edit (from Profile or the Timetable tune icon).
* About you: name, Student ID (exactly 10 digits), phone, faculty dropdown (9 options). Needed before the student may register.
* Interests: 20 selectable chips (Football, Coding, AI, Volunteering ...).
* Preferred categories: 8 chips (Sports, Music, Festival, Academic, Volunteer, Club, Career, Workshop).
* Free time slots: add weekday + start/end time in a bottom sheet (validated end after start), shown as removable chips. No slots means "free any time".
* Save button pinned at the bottom.

### 4.6 Student shell (`student/student_shell.dart`)
Bottom navigation with four tabs: **Home, Timetable, My Events, Profile**. Tabs keep their scroll position.

### 4.7 Home tab (`student/home_tab.dart`)
* Greeting with first name, search box (matches title, venue, organizer, topic tags).
* **Nearby** chip: asks for GPS, then limits the list to 5 km. Shows "Locating..." while waiting. Distance is shown on every card once location is known.
* Category chips with icons: All plus 8 categories.
* **Recommended for you** carousel (top 5 by score) with "% match" and the first reason. Shown only when no filter or search is active.
* **All events** list with count. Each card shows date, time, venue, distance and a badge: the student's status (Registered, Waiting list, Attended) or capacity ("12 spots left" / "Full - waiting list").
* States: loading, error with message, empty ("No events found", with a Nearby-specific hint).

### 4.8 Event detail (`student/event_detail_screen.dart`)
Picture or category-icon placeholder, category badge and status/capacity badge, title; info card with date, time, location (with "x km from you"), **Open in Google Maps**, organizer, seats ("45 / 100 registered - 3 waiting"); **"X% match for you"** card listing every reason (hidden once registered); About text; **Add to Google Calendar**. The bottom button changes with state: *Register*, *Join waiting list*, *View my ticket*, *On waiting list - view status*, or *Event has ended* (disabled). "Event not found" state if the organizer deleted it.

### 4.9 Confirm registration (`student/confirm_registration_screen.dart`)
Review-before-commit. Shows event summary and the student's own details with an **Edit** shortcut. If a detail is missing it shows a warning and disables the button. Button reads *Confirm registration* or *Confirm - join waiting list*. After success it shows either "You're registered, reminder 1 hour before" or "Event is full, you are on the waiting list" and replaces itself with the ticket.

### 4.10 My ticket / registration detail (`student/registration_detail_screen.dart`)
Status badge, event title, date, time, location, "Registered as name - ID", check-in time once scanned. Then, depending on status:
* Registered or attended: **QR card** with white background and quiet zone.
* Waiting list: explanation that the student moves up automatically.
* Attended but no certificate yet: notice that it appears when the organizer issues it.
* **Add to Google Calendar** for active registrations.
* **Download certificate** (bottom bar) when ready.
* **Cancel registration** as a quiet red text button at the end of the page with a confirm dialog (not for past or attended events).

### 4.11 Timetable tab (`student/timetable_tab.dart`)
The CSC661 headline feature. Events are grouped by day. Registered events are fixed rows; suggested events show "% match - suggested" and a checkbox. A list **Not suggested (N)** explains each rejected event (clashes with X, outside free time, low match) and opens the event. The pinned bottom button **Add N events to Google Calendar** sends the fixed events plus the ticked suggestions. Tune icon opens profile editing. Loading, error and two empty states (no preferences yet vs. nothing fits).

### 4.12 My Events tab (`student/my_events_tab.dart`)
Segmented **Upcoming / Past** toggle, cards built from the saved registration snapshot (so they still work if the event is deleted), status badge on each, loading / error / empty states.

### 4.13 Certificates (`student/certificates_screen.dart`)
All certificates earned (attended and issued), each with **Download PDF** (opens the share sheet). Loading and empty states.

### 4.14 Profile (`shared/profile_tab.dart`, both roles)
Avatar initial, name, email, role. Students also see Student ID, phone, faculty, interest chips, **Edit profile, interests and free time** and **My certificates**. **Sign out** is a quiet red button at the end with a confirm dialog.

### 4.15 Organizer shell (`organizer/organizer_shell.dart`)
Two tabs: **Dashboard** and **Profile**.

### 4.16 Organizer dashboard (`organizer/dashboard_tab.dart`)
Four stat tiles (My events, Upcoming, Seats taken, On waiting lists). "Your events" list (upcoming first, then past) with Ended or capacity badge. Floating **Create event** button at bottom-right. Loading, error and empty states.

### 4.17 Create / edit event (`organizer/event_form_screen.dart`)
One screen for both modes. Title, description, category chips, topic tags (same list students pick from, so matching is exact), native date picker and start/end time pickers, venue name, **Use my current location for the venue** (GPS fills latitude and longitude), latitude/longitude with range checks, capacity, optional image URL. Rules: end after start, new events must be in the future, capacity cannot be lower than seats already taken. **Publish event / Save changes** pinned at the bottom; **Delete event** (edit mode only) at the end with a confirm dialog.

### 4.18 Manage event (`organizer/event_manage_screen.dart`)
Event summary; live stat tiles (Registered of capacity, Waiting list, Attended, Attendance rate); attendee list sorted by name with status badges (cancelled hidden); edit icon. Bottom bar: **Certificates** (issues to every attended student not yet certified, reports how many), **Export** (choose CSV or PDF), and the main **Scan attendance QR** button (disabled after the event ends).

### 4.19 QR scanner (`organizer/scanner_screen.dart`)
Full-screen camera with a framing box, "N scanned" counter, large green or red result banner plus vibration, 56 dp torch button, automatic re-arming after 2.5 seconds so the organizer can scan continuously one-handed. Each scan is checked by the rules in section 5.5.

---

## 5. Core logic in detail

### 5.1 Weighted Scoring Algorithm (`algorithms/recommendation_engine.dart`)
`score = sum(weight x criterion) / sum(weights of criteria that could be evaluated)`, always between 0 and 1.

| Criterion | Weight | How it is computed |
|---|---|---|
| Interests | 0.40 | matching keywords between (event tags + category) and the student's interests; 2 or more matches = 1.0, 1 match = 0.5 |
| Preferred category | 0.25 | 1 if the event category is preferred, else 0 |
| Participation history | 0.20 | share of the student's attended events that are in this category |
| Proximity (GPS) | 0.10 | `1 - distance / 10 km`, clamped to 0..1 (Haversine) |
| Popularity | 0.05 | registered / capacity |

A criterion with no data (no interests chosen, no history yet, GPS off, event without venue) is left out of both numerator and denominator, so new students are not penalised. Ended events and events the student already registered for or attended are skipped. Ties are broken by earlier start time. Each result carries human-readable **reasons** shown in the UI. Worked example: interest 0.5, category 1.0, popularity 0 with no history or GPS gives (0.40x0.5 + 0.25x1 + 0.05x0) / 0.70 = **64%** (covered by a test).

### 5.2 Smart timetable (`algorithms/timetable_generator.dart`)
Greedy by rank. Start with registered events as fixed blocks, walk the ranked list, accept an event only if (a) score is at least 0.30, (b) it fits one of the student's free slots (empty list = any time), (c) it does not overlap any accepted or fixed event including a 15-minute buffer, and (d) fewer than 10 suggestions are already accepted. Every rejected event keeps its reason. Output is sorted by start time.

### 5.3 Registration and waiting list (`services/registration_service.dart`)
* Firestore **transaction**: re-reads the event and registration, decides registered or waitlisted, writes the registration and increments the right counter. Two students cannot take the last seat.
* Document ID is `eventId_userId`, so duplicates are impossible.
* **Cancel:** status becomes cancelled, the counter decrements, then the oldest waitlisted student (by registration time) is promoted.
* The registration stores a snapshot of student and event fields so lists need no extra reads.

### 5.4 QR attendance
QR text is `eventifyu:v1:<eventId>:<userId>:<secretToken>`. The token is random (16 characters, secure random) and created at registration.

### 5.5 Check-in rules (`RegistrationService.checkIn`)
Rejects, with a plain-language message: not an EventifyU QR; ticket for another event; check-in earlier than 1 hour before start; event already ended; registration not found; wrong token; already checked in (shows the time); still on waiting list; cancelled. Otherwise marks the student attended with a time stamp inside a transaction.

### 5.6 Certificates (`services/certificate_service.dart`)
Landscape A4 PDF with name, student ID, faculty, event title, date, venue, organizer and a certificate number. Only produced when status is attended **and** the organizer has issued it. Shared through the system share sheet.

### 5.7 Reports (`services/report_export_service.dart`)
Attendance CSV and PDF built from one shared row builder (No, Name, Student ID, Faculty, Status, Checked-in time). The PDF adds event details and totals.

### 5.8 Notifications (`services/notification_service.dart`)
Local reminder 1 hour before each event the student registers for (inexact alarm, so no special exact-alarm permission); reminder cancelled when the registration is cancelled. FCM token is saved to the user document; foreground FCM messages are shown as local notifications.

### 5.9 GPS (`services/location_service.dart`)
Checks that location is on, requests permission, handles "denied" and "denied forever" with clear messages, reads a high-accuracy fix with a 10-second limit, and opens the venue in Google Maps. Location is used only on the phone and never stored.

### 5.10 Google Calendar (`services/calendar_service.dart`)
Signs in with only the `calendar.events` scope, inserts events with a deterministic ID (a second press does not create duplicates; HTTP 409 counts as "already there") and a 60-minute popup reminder.

---

## 6. State management (Provider)

| Provider | Type | Holds | Main actions |
|---|---|---|---|
| `AuthProvider` | ChangeNotifier | Firebase uid, profile (`AppUser`), status loading/signedOut/signedIn, busy flag | sign in/up, Google, reset password, sign out, update profile, saves FCM token |
| `EventProvider` | ChangeNotifier (user-scoped) | live events list, category, search text, nearby toggle, loading/error | `filtered(origin)`, `byId`, `forOrganizer`, `upcoming`, setters |
| `RegistrationProvider` | ChangeNotifier (user-scoped) | the student's registrations, loading/error/busy | register (with profile gate and reminder), cancel, download certificate, `upcoming`, `past`, `certificates` |
| `LocationProvider` | ChangeNotifier | coordinates, status idle/loading/ready/error, message | `refresh`, `distanceKmTo`, `openInMaps`, `openSettings` |
| `CalendarProvider` | ChangeNotifier | busy flag | `addEvents` |
| `OrganizerProvider` | ChangeNotifier | busy flag | save/delete event, check in, issue certificates, export CSV/PDF, `watchAttendees` |
| `PersonalizationState` | immutable derived value (`ProxyProvider4`) | ranked recommendations, timetable result | recomputed whenever profile, events, registrations or GPS change |
| `UserScopedNotifier` | base class | - | restarts streams when the user changes, stops on sign-out |

Mapping to the proposal list: event selection = EventProvider, personalized recommendations = PersonalizationState.ranked, smart timetable = PersonalizationState.timetable, registration status = RegistrationProvider.
Usage rules: `watch` for lists that must rebuild, `read` inside button callbacks, `select` for single fields such as busy flags.

---

## 7. Reusable components (DRY)

| Widget | Replaces / used by |
|---|---|
| `AppButton` (primary gradient, secondary, text, danger, loading, icon) | every button in the app |
| `AppTextField` (visible label, show/hide password) | all forms |
| `AppCard` | every white panel |
| `AppChip`, `ChipRow`, `MultiChipSelector` | category filters, interests, categories, event topics |
| `AppSegmentedControl` | Student/Organizer, Upcoming/Past |
| `EventCard`, `RecommendedEventCard` | Home, My Events, Timetable, Dashboard, Certificates |
| `EventThumbnail` | image or category-icon placeholder |
| `StatusBadge` (registration and capacity variants) | all status pills |
| `DetailRow` | event detail, ticket, profile, confirm |
| `BottomActionBar` | pinned primary action on 8 screens |
| `SectionHeader`, `StatTile`, `QrTicketCard`, `AppLogo` | headers, dashboard numbers, ticket QR, brand mark |
| `EmptyState`, `ErrorState`, `LoadingView` | the three data states |
| `AvailabilityEditor` | free-time slots |
| `AddToCalendarButton` | event detail, ticket, timetable |
| `AuthScaffold` + `GoogleSignInSection` | sign in and sign up |
| `ProfileTab` | student and organizer profile (merged from 4 CSC660 screens) |
| `runGuarded`, `showSnack`, `confirmDialog` | one error-handling and feedback path for the whole app |

Other extractions: formatters, validators, constants (collections, categories, interests, faculties, scoring weights), colour/spacing/type tokens.

---

## 8. Data model and Firebase

Collections: `users/{uid}`, `events/{eventId}`, `registrations/{eventId_userId}`. Fields are listed in `docs/FIRESTORE_SCHEMA.md`.
* Models read missing fields with defaults, so CSC660 documents still load (old `admin` role is read as organizer).
* No composite indexes are needed: queries use equality filters or one `orderBy`; sorting is done on the phone.
* One live events stream for the whole app; filtering and search happen on the phone (campus scale).

### Security rules (`firestore.rules`)
Users read and write only their own profile. Only organizers create events and only the owner edits or deletes them; any student may change only the two seat counters. A registration can be created only by its own student with the correct ID, read by that student or the event's organizer, and updated by the student (cancel), the organizer (attendance, certificates) or, for waiting-list promotion, by another student changing only `waitlisted` to `registered`.

---

## 9. UI/UX design

### 9.1 Identity kept from the CSC660 Figma
Evenro template look (v4): orange accent, charcoal buttons, off-white canvas, dark Home header, orange ticket frame, Inter typeface. Flow and features unchanged from v3.

### 9.2 Design tokens (`core/theme`)
* Colour: primary `#F76C11` (fills, with dark `#1B1C24` text), primaryDark `#B8480A` (small orange text), primarySoft `#FEF1E6`, charcoal `#2A2D36` (primary buttons, Home header), background `#FBFBFB`, text `#1F2029` / `#5F6270`, success `#16784A`, warning `#8F5200`, error `#C62828`, info `#3558C8`. Contrast measured: dark text on orange 5.7:1, white on charcoal 13.7:1, orange text on white 5.1:1, secondary text 5.9:1, status colours at least 4.7:1 on their badge tint.
* Spacing: 4-point scale (4, 8, 12, 16, 24, 32).
* Radius: 8 badges, 12 buttons and fields, 16 cards, 24 large frames, pill only for chips.
* Type scale: 26 headline, 18 title, 15 subtitle, 14 body, 12 caption (minimum).
* Sizes: 44 dp chips and segments, 48 dp icon buttons, 52 dp buttons, 56 dp torch.
* Motion: 180-250 ms, zero when the OS asks to reduce motion.

### 9.3 HCI principles and where they appear
| Principle | Examples |
|---|---|
| Visibility of system status | button spinners, snackbars after every action, "Locating...", status badges, "Not suggested" reasons, live seat counts |
| Consistency | one button, field, card, chip, badge; tokens for all values |
| Error prevention | review-then-confirm registration, validators, profile gate, capacity not below seats taken, future-only dates, confirm dialogs for cancel, delete and sign out |
| Recognition over recall | visible labels, native date and time pickers, chips instead of typing |
| Feedback | vibration plus green or red banner on each scan |
| Error recovery | `ErrorMessages` turns Firebase codes into plain sentences, "Try again" on error state |
| Affordance | chevrons on tappable cards, primary filled vs secondary outlined vs destructive red text |
| Flexibility | Skip onboarding, Edit shortcut on the confirm screen |
| Transparency | "Why we recommend this" card and match percentage |

### 9.4 Thumb-zone rules
* Navigation bar at the bottom (4 tabs for students, 2 for organizers).
* One primary action per screen pinned in `BottomActionBar`: Register, Confirm, Save, Publish, Scan QR, Add to calendar, Download certificate.
* Create event is a floating button at bottom-right (right-thumb arc); the QR scanner re-arms itself so scanning needs no taps.
* Rare or destructive actions (Cancel registration, Delete event, Sign out) are red text-only buttons at the end of the page, never next to the primary button, always behind a confirm dialog.
* Rare actions that belong at the top (Skip, Edit event) stay in the top corners on purpose.

### 9.5 Changes from the CSC660 design (17 findings in `docs/UIUX_AUDIT.md`)
Larger readable type, visible field labels, removed fake "Remember me" and the dead notification bell, Student/Organizer choice only at sign-up, renamed "My Event / Past Event" to Upcoming / Past, added Recommended carousel, Nearby, distance, status badges, Why-recommended card, ticket actions (calendar, certificate, cancel), a Timetable tab, merged duplicate profile and settings screens, higher-contrast colours, icon plus text on every status.

### 9.6 Anti-slop audit
Audit 001 (15 findings) was applied: contrast, keyboard-operable segmented control, 44 dp targets, loading and error states, relevant icons instead of sparkles, specific button wording, comment cleanup, image semantics, minimum-height buttons, reduced-motion support, and a `DESIGN.md` recording the reason for each design choice. Open items: running the app (R-35) and replacing placeholder logo, Google "G" and sample coordinates.

---

## 10. Coding standards

* Pure-Dart algorithms (no Flutter, no Firebase) so they run in plain unit tests.
* Models are immutable (`const` constructors, `copyWith`), with tolerant `fromMap` readers.
* Services throw `AppException` with a user-ready message for business-rule failures; the UI shows it through `runGuarded`.
* No Firebase import in any screen or widget.
* Providers never call `notifyListeners()` during widget build (the user-scoped base class only starts streams; the streams notify later).
* Constants and weights live in one file each; no magic numbers in screens.
* Comments explain why (short "Q&A" notes on key modules), not what; see the anti-slop rules.
* Lints: `flutter_lints` plus `prefer_const_constructors`, `avoid_print`.

### Tests
12 unit tests: 6 for the recommendation engine (worked 64% example, ordering, cold start, excluded and ended events, proximity, history boost) and 6 for the timetable (clash keeps higher rank, 15-minute buffer, registered events block suggestions, free-slot filter, low-score filter, time ordering).

---

## 11. Maintenance guide

| Task | Where |
|---|---|
| Tune recommendation weights, nearby radius, buffer, minimum score | `core/constants/scoring_config.dart` |
| Add an event category | `EventCategories.list` and `iconFor` in `core/constants/app_constants.dart` |
| Add interests or faculties | `Interests.list`, `Faculties.list` in the same file |
| Change check-in window or reminder lead time | `AppConfig` in the same file |
| Change colours, spacing, text styles | `core/theme/` only (never inside a screen) |
| Add a new screen | create it in `screens/`, add a route in `core/routes.dart`, read data through a provider |
| Add a new data source | new service in `services/`, inject in `app_providers.dart`, expose through a provider |
| Change the database | only `services/` (and `firestore.rules`) |
| Add a new status or button style | extend `StatusBadge` or `AppButtonVariant` so every screen gets it |
| Change a Firebase collection name | `FirestorePaths` |

Conventions: one widget per concern, IDs not objects in routes, derived data computed in `PersonalizationState`, errors worded in `ErrorMessages`.

---

## 12. Known limitations (state these before the lecturer does)

1. Not compiled or run yet; package versions are pinned to ranges the code was written against.
2. Waiting-list promotion runs on the cancelling student's phone; production should use a Cloud Function (this would also allow "a seat opened" push notifications).
3. Anyone can choose Organizer at sign-up (demo convenience); production needs approval or custom claims.
4. The QR token is fixed per registration, not rotating.
5. Greedy timetable preserves ranking but does not maximise the total score (weighted interval scheduling is future work).
6. No automated UI or integration tests, only the algorithm unit tests.
7. Placeholder logo, Google "G" and sample coordinates.
8. Monetization (customised university versions) is a future plan only, as stated in the proposal.

## 13. Future enhancements
Cloud Functions for promotion and push; rotating QR; optimal scheduling (dynamic programming); embedded map; geofenced check-in (from CSC660 future list); in-app certificate designer (CSC660 list); dark theme; organizer approval workflow; integration and widget tests; admin analytics for the monetization plan.

---

## 14. Related documents
`README.md` (overview), `DESIGN.md` (design direction), `docs/ARCHITECTURE.md`, `docs/UIUX_AUDIT.md`, `docs/PROPOSAL_TRACEABILITY.md`, `docs/QA_TALKING_POINTS.md`, `docs/FIRESTORE_SCHEMA.md`, `docs/SETUP.md`, `anti-slop/audit-001-2026-12-05.md`, `anti-slop/fix-report-001.md`.
