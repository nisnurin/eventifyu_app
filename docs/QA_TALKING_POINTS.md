# Lecturer Q&A talking points

Short answers you can say out loud. File names tell you where to point.

## Algorithms

**Q1. How does the recommendation work?**
Each upcoming event gets a score from 0 to 1: `score = sum(weight x criterion) / sum(weights that could be evaluated)`.
Weights: interests 0.40, preferred category 0.25, participation history 0.20, GPS proximity 0.10, popularity 0.05. (`recommendation_engine.dart`, weights in `scoring_config.dart`)

**Q2. Show me one calculation.**
Student likes Football + Coding, prefers Sports, no history, no GPS. Event: Sports, tags Football + Futsal, empty.
Interest = 1 match / 2 = 0.5. Category = 1.0. Popularity = 0.
Score = (0.40x0.5 + 0.25x1.0 + 0.05x0) / (0.40+0.25+0.05) = 0.45 / 0.70 = **64%**. (This exact case is in `test/recommendation_engine_test.dart`.)

**Q3. Why weighted scoring, not machine learning?**
Cold start: a new campus app has almost no data to train on. Weighted scoring works on day one, is cheap on a phone, and is explainable ("why recommended" card). ML / collaborative filtering is future work once data exists.

**Q4. Why divide only by the weights you could evaluate?**
Otherwise a new student (no history, GPS off) would lose up to 30% on every event, and scores would not be comparable between students.

**Q5. How is participation history used?**
Only `attended` registrations count. History score = share of the student's attended events in that event's category.

**Q6. How does the timetable avoid overlaps?**
Greedy by rank: start with events already registered (fixed), go through the ranked list, accept an event only if (a) score >= 0.30, (b) it fits a free time slot, (c) it does not overlap an accepted/fixed event (+15 min travel buffer). Rejected events are shown with the reason. (`timetable_generator.dart`)

**Q7. Why greedy and not optimal?**
The proposal says "prioritise highly ranked events that do not overlap". Greedy is simple, O(n x k) and keeps the student's top choices. Weighted interval scheduling (dynamic programming) would maximise total score; listed as future work. Reference in the proposal (MDPI 2020, Electronics 9(10) 1583) supports ranking + scheduling for event recommendation.

**Q8. What if the student has no free-time slots?**
Empty list means "free any time" (`_fitsAvailability`).

## State management

**Q9. Why Provider?**
Required by CSC661; officially recommended, small, easy to test, enough for this app. Every screen watches a Provider; services are injected once in `app_providers.dart`.

**Q10. Why are recommendations a ProxyProvider and not a ChangeNotifier?**
They are derived: a pure function of profile + events + registrations + GPS. Recomputing an immutable snapshot whenever an input changes means they are never stale.

**Q11. `watch` vs `read` vs `select`?**
`watch` rebuilds when the provider changes (lists). `read` is for one-off actions in callbacks (button press). `select` rebuilds only when one field changes (e.g. `isBusy`).

## Firebase / data

**Q12. How do you stop two students taking the last seat?**
Firestore transaction in `RegistrationService.register`: read event + registration, decide registered vs waitlisted, write both. If someone else changed the event meanwhile, Firestore retries.

**Q13. How are duplicates prevented?**
Registration document id is `eventId_userId`; the transaction also checks an active registration exists.

**Q14. What happens when someone cancels?**
Status becomes `cancelled`, counter decrements, then the oldest waitlisted registration (by `createdAt`) is promoted. Limitation: runs on the cancelling phone; production = Cloud Function.

**Q15. Why copy event fields into the registration?**
No JOIN in Firestore. One query gives My Events, attendance lists and exports; certificates stay correct if the event is edited.

**Q16. Security?**
`firestore.rules`: users read/write only their own profile; only organizers create events and only the owner edits/deletes; students can only change seat counters; only the owner or the event's organizer can touch a registration. Limitation: role is self-chosen at sign-up in the prototype.

## QR / attendance

**Q17. Can a student share a screenshot of the QR?**
The QR is bound to one event + one student + a secret token, and a second scan says "already checked in". Check-in only opens 1 hour before start. It is not rotating; that is future work.

**Q18. What does the QR contain?**
`eventifyu:v1:<eventId>:<userId>:<token>` (`qr_payload.dart`). The scanner re-checks the token in Firestore.

## GPS / Calendar / Notifications

**Q19. Privacy of location?**
Requested only when the student taps Nearby (or the organizer taps "use my location"). Used on the device to compute distance; never stored.

**Q20. Why open Google Maps instead of an embedded map?**
No API key / billing needed, lighter app, familiar navigation. Embedded map is a possible enhancement.

**Q21. How do you avoid duplicate Google Calendar events?**
Deterministic event id built from the EventifyU id; a 409 response is treated as "already added".

**Q22. Why only the `calendar.events` scope?**
Least privilege: we create events, we do not need to read the whole calendar.

**Q23. Why inexact alarms for reminders?**
Avoids the special exact-alarm permission; a reminder 1 hour before does not need second precision.

## UI/UX

**Q24. What did you change from CSC660 and why?** -> `UIUX_AUDIT.md` (17 findings, each mapped to a fix).

**Q25. What is the thumb-zone rule?**
Frequent actions bottom-centre/right (nav bar, pinned primary button, create FAB, scan button). Rare/destructive actions (cancel, delete, sign out) are red text at the end of the page and need confirmation.

**Q26. How did you pick colours?**
Colours come from the Evenro template (orange #F76C11, charcoal buttons). White on that orange is only 2.95:1, so orange fills carry dark text (5.7:1) and small orange text uses a darker #B8480A (5.1:1); secondary text #5F6270 = 5.9:1. An audit found my first success/warning colours were only about 3.6:1 as 12 sp badge text, so they were darkened (see anti-slop/audit-001).

## Code quality

**Q27. Where is DRY applied?** -> `ARCHITECTURE.md` section 5 (17 extractions).

**Q28. How do you test?**
Unit tests for both algorithms (pure Dart, no device): `flutter test`. Manual test script for the rest is in `SETUP.md` section 8.

**Q29. What are the limits of your project?** -> `ARCHITECTURE.md` section 7. Being upfront about them is stronger than hiding them.
