# UI/UX audit of the CSC660 Figma + report, and what changed

## A. Audit of the attachments

### Strengths to keep (identity)
* CSC660 identity (purple, navy) was replaced in v4 by the Evenro template look: orange accent, charcoal buttons, off-white canvas, dark Home header, orange ticket. See `DESIGN.md`.
* Clear flow: Splash -> Onboarding -> Sign in/up -> Home -> Event -> Confirm -> Ticket with QR.
* Bottom-pinned primary buttons (Register, Confirm Registration, Download) - already thumb-friendly.
* Good report practices: SingleChildScrollView to avoid keyboard overflow, avoiding `withOpacity`, <2 s splash.

### Gaps and problems found

| # | Where (Figma / report) | Problem | HCI / rule broken |
|---|---|---|---|
| 1 | All screens | Text ~8-10 px (captions, "Image Placeholder", dates) | Legibility, hierarchy |
| 2 | Sign in/up | Labels exist only as placeholders; disappear when typing | Recognition over recall |
| 3 | Sign in | "Remember me" checkbox but Firebase always persists sessions | Honesty / false affordance |
| 4 | Sign in/up | User/Admin toggle on sign-in as well as sign-up; Admin sign-up open to everyone | Error prevention, security |
| 5 | Success screen | Text says "Successfully Create" on a *login* screen; extra screen with no action | Consistency, wording |
| 6 | Home | Bell icon with badge, no screen defined for it | Dead control (affordance) |
| 7 | Home | Category pills ~32 px high | Touch target < 44-48 |
| 8 | Home | No personalization, no GPS - nothing for CSC661 | Proposal gap |
| 9 | Home / My Events | Cards show date only; no status (registered / full) | Visibility of system status |
| 10 | My Event | Title "My Event" with tabs "My Event" and "Past Event" | Confusing labels |
| 11 | Event details | Back and Share buttons top corners; big image pushes facts down | Thumb zone, hierarchy |
| 12 | Event details | No distance / map, no explanation of why shown | Proposal gap |
| 13 | Registration detail | Only "Download Registration"; no cancel, calendar, certificate | Missing user control |
| 14 | Report | Separate student + admin profile + 2 settings screens each | Duplicate patterns |
| 15 | Report | Bottom nav had Home/Events/Profile/Settings (4) but Figma shows 3 | Inconsistency |
| 16 | Light grey text (#B0B0B0-ish) on white | Contrast < 3:1 | Accessibility |
| 17 | Colour-only status | Green/red without icon or text | Accessibility |

## B. Improvements applied

| # | Change | File |
|---|---|---|
| 1 | Type scale with 12 sp minimum: headline 26 / title 18 / subtitle 15 / body 14 / caption 12 | `core/theme/app_text_styles.dart` |
| 2 | Visible labels above every field; password show/hide with 48 dp target | `widgets/app_text_field.dart` |
| 3 | "Remember me" removed; "Forgot password" really sends a reset email | `sign_in_screen.dart` |
| 4 | Role chosen once, at sign-up; sign-in reads role from profile; note about approval in docs | `sign_up_screen.dart` |
| 5 | Replaced the extra screen with a snackbar and direct entry (fewer steps) | `core/utils/feedback.dart` |
| 6 | Bell removed (no dead controls) | `home_tab.dart` |
| 7 | Chips and segmented-control segments are 44 dp tall (Material icon buttons 48 dp) | `widgets/app_chip.dart`, `app_segmented_control.dart` |
| 8 | **Recommended for you** carousel with % match + reason; **Nearby** chip; distance on cards | `home_tab.dart`, `event_card.dart` |
| 9 | Status badge (icon + text + colour) on every card | `widgets/status_badge.dart` |
| 10 | Renamed to **Upcoming / Past** | `my_events_tab.dart` |
| 11 | Shorter header, facts first, "Open in Google Maps", "Why we recommend this" card | `event_detail_screen.dart` |
| 12 | Same screen, plus GPS + explanation | `event_detail_screen.dart` |
| 13 | Ticket screen: status, QR, certificate button, add to Google Calendar, cancel (quiet + confirm) | `registration_detail_screen.dart` |
| 14 | One shared profile screen for both roles | `shared/profile_tab.dart` |
| 15 | Final nav: **Home, Timetable, My Events, Profile** (student); **Dashboard, Profile** (organizer) | `student_shell.dart`, `organizer_shell.dart` |
| 16 | Secondary text #5F6270 (5.9:1); orange #F76C11 only with dark text (5.7:1), white on charcoal buttons 13.7:1; status colours darkened after the anti-slop audit so 12 sp badge text is at least 4.7:1 on its tint | `core/theme/app_colors.dart` |
| 17 | Every status has icon + label | `status_badge.dart` |

## C. HCI principles -> where you can point

| Principle | Example in the app |
|---|---|
| Visibility of system status | Spinners on buttons (`isLoading`), snackbars after every action, "Locating...", status badges, timetable "Not suggested" list with reasons |
| Consistency | One button, field, card, chip, badge; one token file for colour / spacing / type |
| Error prevention | Review-before-confirm screen, validators, profile gate before registering, capacity not below seats taken, event must be in future, confirm dialogs for cancel / delete / sign out |
| Recognition over recall | Visible labels, native date/time pickers, interest chips instead of typing |
| Feedback | Vibration + green/red banner on every QR scan |
| Help users recover | `ErrorMessages` turns Firebase codes into plain sentences, "Try again" on error state |
| Affordance | Chevron on tappable cards, filled primary vs outlined secondary vs red text destructive |
| Flexibility | Skip onboarding, "Edit" shortcut on confirm screen |

## D. Thumb-zone rules used

Assumption: one-handed use, right thumb, phone ~6 inch. Easy zone = bottom-centre/right; hard zone = top corners.

| Rule | Applied |
|---|---|
| Primary navigation at the bottom | `NavigationBar` in both shells |
| ONE primary action per screen, pinned at the bottom | `BottomActionBar`: Register, Confirm, Save, Scan QR, Publish, Add to calendar |
| Frequent organizer action in the thumb arc | "Create event" floating button bottom-right; "Scan attendance QR" bottom bar |
| Rare / destructive actions out of accidental reach | Cancel registration, Delete event, Sign out: red text only, at the END of the scroll, never next to the primary button, always behind a confirm dialog |
| Rare actions at top | "Skip" (onboarding), "Edit" (manage event) - top corners on purpose |
| Targets >= 44 dp | Buttons 52 dp, chips and segments 44 dp, icon buttons 48 dp, checkboxes padded, torch button 56 dp |
| Keep keyboard from hiding the CTA | Scrollable forms + bottom bar sits above keyboard |

## E. Design tokens (single source of truth)

* Colour: `core/theme/app_colors.dart`
* Spacing 4-pt scale (4, 8, 12, 16, 24, 32), radius 8/12/16/24, sizes (48 touch, 52 button): `core/theme/app_spacing.dart`
* Typography: `core/theme/app_text_styles.dart` (Inter)
* Wired into `ThemeData`: `core/theme/app_theme.dart`

## F. Things I could not verify

* Screenshots of the new screens are not included (the app was not run). Please capture them after setup for your report.
* The Google "G" on the sign-in button is a text stand-in; use the official asset to follow Google branding.
