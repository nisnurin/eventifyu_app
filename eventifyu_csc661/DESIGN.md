# EventifyU design direction

Source of direction for UI work (anti-slop rule R-37). Taken from the CSC660 Figma, then tightened for CSC661. Tokens live in `lib/core/theme/`.

## Identity
Campus events app for UiTM students and organizers. Friendly, clear, quick to scan one-handed. Visual language from the Evenro event-booking template (Figma Community): orange accent, charcoal buttons, off-white canvas, dark header on Home, orange ticket card. The flow and features stay EventifyU's own.

## Colour (with the reason for each)
| Token | Value | Why |
|---|---|---|
| primary | `#F76C11` | Template orange. Only 2.95:1 with white, so it is used for fills (logo tile, onboarding panel, ticket frame, selected chip, FAB, avatar) with dark `onPrimary` text (5.7:1), never white text. |
| onPrimary | `#1B1C24` | Text and icons on orange fills. |
| primaryDark | `#B8480A` | Same hue for small orange text and active nav icon on white (5.1:1) or the tint (4.8:1). |
| primarySoft | `#FEF1E6` | Template peach tint for placeholders and the onboarding illustration. |
| charcoal / charcoalLight / charcoalDeep | `#2A2D36` / `#3E414A` / `#242632` | Primary button gradient (white text 13.7:1) and Home header gradient. Matches the template's dark "SIGN IN" and "BUY A TICKET" buttons. |
| background / border | `#FBFBFB` / `#E8E8EC` | Template canvas and outlines. |
| textPrimary / textSecondary | `#1F2029` / `#5F6270` | 15.7:1 and 5.9:1 on the canvas. |
| success / warning / error / info | `#16784A` / `#8F5200` / `#C62828` / `#3558C8` | All at least 4.7:1 on their own badge tint. Always paired with an icon and a label. |

## Typography
Inter (via `google_fonts`), the clean sans the template uses. Scale: 26 headline, 18 title, 15 subtitle, 14 body, 12 caption (minimum).

Deviations from the template, on purpose: white text on orange fails WCAG AA, so orange surfaces carry dark text; the active nav item uses the darker orange.

## Shape and spacing
4-pt spacing scale (4, 8, 12, 16, 24, 32). Radius: 12 buttons and fields, 16 cards, 8 status badges, full pill only for filter chips and the match pill. Touch targets: 44 dp minimum on chips and segments, 48 dp for icon buttons, 52 dp for buttons.

## Motion
Low. Short 180 to 250 ms transitions on the segmented control, onboarding dots and page change. All of it is switched off when the OS "reduce motion" setting is on.

## Icons
Material rounded/outlined, chosen for meaning (calendar, place, ticket, QR). No sparkle or "AI" glyphs.

## Copy
Plain, specific, no marketing buzzwords. Button labels name the action ("Create my account", "Confirm registration", "Scan attendance QR").

## Placeholders that still need your real assets
* App logo: the "e" is drawn in code. Replace with your Figma export.
* Google "G" on the sign-in button: replace with the official asset.
* `docs/sample_events.json`: coordinates are `0.0` placeholders.
