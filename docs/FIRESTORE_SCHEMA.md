# Firestore schema

## users/{uid}
| Field | Type | Notes |
|---|---|---|
| email, name | string | |
| role | `student` / `organizer` | old CSC660 value `admin` is read as organizer |
| studentId, phone, faculty | string | needed before registering |
| interests | string[] | from `Interests.list` |
| preferredCategories | string[] | from `EventCategories.list` |
| availability | map[] | `{weekday 1-7, startMinute, endMinute}` |
| profileSetupDone | bool | missing = true (old accounts) |
| fcmToken | string | for push |

## events/{eventId}
| Field | Type |
|---|---|
| title, description, category, venueName, organizerId, organizerName, imageUrl | string |
| tags | string[] (same list as student interests) |
| latitude, longitude | number |
| startTime, endTime | timestamp (same calendar day) |
| capacity, registeredCount, waitlistCount | number |

## registrations/{eventId_userId}
| Field | Type | Notes |
|---|---|---|
| eventId, userId | string | |
| status | `registered` / `waitlisted` / `attended` / `cancelled` | |
| qrToken | string | secret inside the QR |
| createdAt, attendedAt | timestamp | waiting-list order = createdAt |
| certificateIssued | bool | set by organizer |
| userName, studentId, faculty | string | student snapshot |
| eventTitle, eventCategory, eventTags, eventStart, eventEnd, eventVenue, organizerName | mixed | event snapshot |

## Indexes
None needed: every query uses equality filters only (`userId ==`, `eventId ==`, `eventId == and status ==`) or a single `orderBy startTime`. Sorting is done on the device.

## Reusing CSC660 data
Models read missing fields with defaults, so old `users` and `events` documents still load. Old events without coordinates are listed but excluded from "Nearby".
