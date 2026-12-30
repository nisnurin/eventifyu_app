
# EVENTIFYU

### Personalized Campus Event Recommendations and Smart Timetable Generation

**Course:** CSC661  
**Group:** CDCS2705B2  
**Institution:** Universiti Teknologi MARA (UiTM) Terengganu  
**Development Framework:** Flutter, Firebase and Provider

## 1. Project Overview

EVENTIFYU is a mobile application designed to help university students discover campus events based on their interests and manage their schedules efficiently.

The application combines personalized event recommendations and smart timetable generation to support student participation in campus activities. It also provides event management features to assist organizers in managing registrations, attendance and digital certificates.

## 2. Problem Statement

Students receive campus event information from different platforms, making it difficult to discover suitable events and manage their schedules.

Event organizers may also face difficulties managing event registrations, attendance records and certificates manually.

EVENTIFYU addresses these problems by providing a centralized mobile application for personalized campus event discovery and event management.

## 3. Group Members

| No. | Name |
|---|---|
| 1 | Nurin Nisrina binti Syazwan Wirdani |
| 2 | Adilah binti Na'am |
| 3 | Nursyarika binti Ahmad Jais |
| 4 | Naif Fudail bin Kamalulbahrin |

## 4. Main Features

The following features are included in the project scope.

### Student Module

- User registration and authentication
- Personalized event recommendations
- Smart timetable generation
- Nearby event discovery using GPS
- Location-based event filtering
- Google Calendar integration
- Event registration and waiting lists
- QR code attendance
- Digital certificates
- Event notifications and reminders

### Organizer Module

- Organizer dashboard
- Event creation and management
- Participant registration management
- QR code attendance scanning
- Digital certificate generation
- Registration and attendance statistics
- PDF and CSV report export

## 5. Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile application development |
| Dart | Programming language |
| Provider (ChangeNotifier) | Application state management |
| Firebase Authentication | User authentication |
| Cloud Firestore | Database and data management |
| Firebase Cloud Messaging | Push notifications |
| Flutter Local Notifications | Local event reminders |
| GPS and Location Services | Nearby event discovery |
| Google Calendar API | Calendar integration |
| QR Code Packages | QR code generation and scanning |
| PDF and CSV Packages | Certificate and report generation |
| Visual Studio Code / Android Studio | Development environment |

## 6. Algorithms and Methods

### 6.1 Weighted Scoring Algorithm

The Weighted Scoring Algorithm ranks campus events based on student interests, preferred event categories and participation history.

Events with higher relevance scores are prioritized in the personalized recommendation list.

### 6.2 Smart Timetable Generation

The timetable generation algorithm considers event rankings, student availability and event schedules.

Highly ranked events are prioritized while schedule-conflict checking prevents overlapping events from being included in the suggested timetable.

### 6.3 State Management

Provider with ChangeNotifier is used to manage application states, including:

- Event selection
- Personalized recommendations
- Smart timetable
- Registration status

### 6.4 GPS and Location Services

GPS and location services support the following features:

- Nearby campus event discovery
- Event distance information
- Location-based event filtering
- Event venue location

## 7. Project Structure

```text
eventifyu_app/
├── android/
├── assets/
├── docs/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── app_providers.dart
│   ├── core/
│   ├── models/
│   ├── algorithms/
│   ├── services/
│   ├── providers/
│   ├── widgets/
│   └── screens/
├── test/
├── web/
├── firestore.rules
├── firebase.json
├── pubspec.yaml
├── DESIGN.md
└── README.md
```

| Directory | Description |
|---|---|
| `core/` | Theme, constants, routes and utilities |
| `models/` | User, event, registration and availability models |
| `algorithms/` | Recommendation and timetable generation algorithms |
| `services/` | Firebase, GPS, Calendar, notifications, QR and reports |
| `providers/` | Provider state management |
| `widgets/` | Reusable user interface components |
| `screens/` | Authentication, student and organizer interfaces |
| `test/` | Unit tests for the recommendation and timetable algorithms |
| `docs/` | Project documentation and setup instructions |

## 8. Proposal Traceability

| Project Requirement | Implementation |
|---|---|
| Provider State Management | `lib/providers/` |
| Weighted Scoring Algorithm | `lib/algorithms/recommendation_engine.dart` |
| Scoring Configuration | `lib/core/constants/scoring_config.dart` |
| Smart Timetable Generation | `lib/algorithms/timetable_generator.dart` |
| GPS and Location Services | `lib/services/location_service.dart` and `lib/providers/location_provider.dart` |
| Google Calendar Integration | `lib/services/calendar_service.dart` |
| Event Registration and Waiting List | `lib/services/registration_service.dart` |
| QR Code Attendance | `lib/widgets/qr_ticket_card.dart` and `lib/screens/organizer/scanner_screen.dart` |
| Organizer Dashboard | `lib/screens/organizer/` |
| Digital Certificates | `lib/services/certificate_service.dart` |
| Report Export | `lib/services/report_export_service.dart` |
| Event Notifications | `lib/services/notification_service.dart` |

For further details, refer to [Proposal Traceability](docs/PROPOSAL_TRACEABILITY.md).

## 9. Installation and Setup

### Prerequisites

- Flutter SDK
- Dart SDK
- Git
- Visual Studio Code or Android Studio
- Android emulator or physical Android device
- Firebase configuration

### Step 1: Clone the Repository

```bash
git clone https://github.com/nisnurin/eventifyu_app.git
```

### Step 2: Open the Project Directory

```bash
cd eventifyu_app
```

### Step 3: Install Dependencies

```bash
flutter pub get
```

### Step 4: Configure Firebase and Google Services

Refer to [Setup Instructions](docs/SETUP.md) for Firebase configuration, Google Sign-In and Google Calendar API setup.

### Step 5: Run the Application

```bash
flutter run
```

## 10. Testing and Validation

Static code analysis:

```bash
flutter analyze
```

Run unit tests:

```bash
flutter test
```

Unit tests are provided for the Weighted Scoring Algorithm and Smart Timetable Generation Algorithm.

Full compilation, runtime testing and feature validation must be completed before the application is considered production-ready.

## 11. Project Documentation

Additional documentation is available in the `docs/` directory.

- [System Architecture](docs/ARCHITECTURE.md)
- [Setup Instructions](docs/SETUP.md)
- [Proposal Traceability](docs/PROPOSAL_TRACEABILITY.md)
- [UI/UX Audit](docs/UIUX_AUDIT.md)
- [Firestore Schema](docs/FIRESTORE_SCHEMA.md)
- [QA Talking Points](docs/QA_TALKING_POINTS.md)

## 12. Future Enhancement

Universities may subscribe to customized versions of EVENTIFYU with advanced reporting and system integration.

Monetization is considered a future enhancement and is not a core prototype requirement.

## 13. Reference

- https://www.mdpi.com/2079-9292/9/10/1583
