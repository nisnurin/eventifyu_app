# Architecture

## 1. Style: layered + Provider (carried over and tightened from CSC660)

CSC660 used a 4-layer architecture (View, Controller, Cloud Model, Local Device). CSC661 keeps the same idea but makes the layers explicit in folders and adds the new algorithm layer.

```
  screens/ + widgets/            VIEW           draws UI, no business logic, no Firebase
          |  watch / read
  providers/                     STATE          Provider (ChangeNotifier) = CSC661 requirement
          |  call
  services/                      DATA + DEVICE  Firebase, GPS, Google Calendar, FCM, PDF/CSV
  algorithms/                    LOGIC          pure Dart: scoring + timetable (unit tested)
          |
  models/  core/                 shared types, tokens, constants, utils
```

**Rule:** a screen never imports a service or Firebase. It talks to a Provider. (Q: "Where would I change the database?" -> only `services/`.)

## 2. Provider map (proposal: "State Management: Provider")

| Proposal bullet | Class | Type |
|---|---|---|
| Event selection | `EventProvider` (live events, category / search / nearby filters) | ChangeNotifier |
| Registration status | `RegistrationProvider` (my registrations, register / cancel / certificate) | ChangeNotifier |
| Personalized recommendations | `PersonalizationState.ranked` | derived (ProxyProvider4) |
| Smart timetable | `PersonalizationState.timetable` | derived (ProxyProvider4) |
| GPS | `LocationProvider` | ChangeNotifier |
| Auth + profile | `AuthProvider` | ChangeNotifier |
| Google Calendar busy state | `CalendarProvider` | ChangeNotifier |
| Organizer actions | `OrganizerProvider` | ChangeNotifier |

**Why recommendations/timetable are *derived* state:** they are a pure function of (profile, events, registrations, GPS). `ProxyProvider4` recomputes them whenever any input changes, so they can never be stale and there is no "refresh" button to forget.

## 3. Data flow example: registering for an event

1. `EventDetailScreen` -> user taps **Register** -> `ConfirmRegistrationScreen`.
2. Confirm button -> `RegistrationProvider.register(event, user)`.
3. Provider checks the profile gate, calls `RegistrationService.register` (Firestore **transaction**: re-read seats, write registration, increment counter).
4. Firestore streams update `RegistrationProvider` and `EventProvider` -> `PersonalizationState` recomputes -> Home, Timetable and My Events refresh automatically.
5. Provider schedules a local reminder (`NotificationService`).

## 4. Auth gate (no manual navigation)

`AppRoot` chooses the screen from state only: splash -> onboarding -> sign-in -> student/organizer shell. Sign-out therefore returns to sign-in automatically, and the back button can never return to a login screen.

## 5. DRY inventory (what was extracted)

| Repeated thing in CSC660 / Figma | Now one reusable piece |
|---|---|
| Hand-styled buttons (gradient, outline, text, red) | `widgets/app_button.dart` |
| Text fields with different paddings / no labels | `widgets/app_text_field.dart` |
| Event row in Home, My Events, Admin dashboard, certificates | `widgets/event_card.dart` (My Events reuses it through `Registration.eventSnapshot`) |
| Category pills, interest pickers | `widgets/app_chip.dart` (`AppChip`, `ChipRow`, `MultiChipSelector`) |
| White rounded panels | `widgets/app_card.dart` |
| Loading / empty / error screens | `widgets/state_views.dart` |
| Registered / Full / Attended pills | `widgets/status_badge.dart` |
| Sticky bottom CTA | `widgets/bottom_action_bar.dart` |
| Label + value rows (detail, ticket, profile) | `widgets/detail_row.dart` |
| Sign in / Sign up layout | `screens/auth/auth_scaffold.dart` |
| Student profile + Admin profile + 2 settings screens | `screens/shared/profile_tab.dart` |
| Add to Google Calendar (3 screens) | `widgets/add_to_calendar_button.dart` |
| try/catch + snackbar in every button | `core/utils/feedback.dart` -> `runGuarded` |
| Date / time / distance formatting | `core/utils/formatters.dart` |
| Collection names, categories, interests | `core/constants/app_constants.dart` |
| Algorithm weights and thresholds | `core/constants/scoring_config.dart` |
| Colours / spacing / text styles | `core/theme/*` |
| "Restart stream when user changes" | `providers/user_scoped_notifier.dart` |

## 6. Key design decisions (short)

* **Firestore doc id `eventId_userId`** for registrations: duplicate registrations are impossible.
* **Snapshot fields inside a registration** (title, times, venue): one query shows My Events, no N+1 reads; certificates stay correct if the event is edited.
* **One live events stream, filtering on the phone:** campus scale, avoids composite indexes.
* **Secret token in the QR:** `eventifyu:v1:<eventId>:<uid>:<token>`; the scanner verifies the token against Firestore.
* **GPS never stored:** distance is computed on the device.

## 7. Known limitations (say these before the lecturer does)

1. Waiting-list promotion runs on the cancelling student's phone; production should use a Cloud Function (also needed to push "a seat opened" notifications).
2. Anyone can choose "Organizer" at sign-up (demo convenience). Production needs approval / custom claims.
3. QR token is per registration, not rotating. CSC660 described "dynamic" QR; rotating tokens are a future step.
4. Greedy timetable maximises the *rank order*, not the total score (see QA doc).
5. Not compiled in the authoring environment (see README).
