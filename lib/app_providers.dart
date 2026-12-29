import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/calendar_provider.dart';
import 'providers/event_provider.dart';
import 'providers/location_provider.dart';
import 'providers/organizer_provider.dart';
import 'providers/personalization_state.dart';
import 'providers/registration_provider.dart';
import 'services/auth_service.dart';
import 'services/calendar_service.dart';
import 'services/certificate_service.dart';
import 'services/event_service.dart';
import 'services/local_prefs_service.dart';
import 'services/location_service.dart';
import 'services/notification_service.dart';
import 'services/registration_service.dart';
import 'services/report_export_service.dart';
import 'services/user_service.dart';

/// The ONE place where services and providers are wired together
/// (dependency injection with Provider).
///
/// Layering rule (easy to defend):
///    Screen  ->  Provider (state)  ->  Service (Firebase / GPS / APIs)
/// Screens never talk to Firebase directly.
class AppProviders extends StatelessWidget {
  const AppProviders({
    super.key,
    required this.notifications,
    required this.child,
  });

  final NotificationService notifications;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // services (stateless, created once)
        Provider<UserService>(create: (_) => UserService()),
        Provider<EventService>(create: (_) => EventService()),
        Provider<RegistrationService>(create: (_) => RegistrationService()),
        Provider<LocationService>(create: (_) => LocationService()),
        Provider<CalendarService>(create: (_) => CalendarService()),
        Provider<CertificateService>(create: (_) => CertificateService()),
        Provider<ReportExportService>(create: (_) => ReportExportService()),
        Provider<LocalPrefsService>(create: (_) => LocalPrefsService()),
        Provider<NotificationService>.value(value: notifications),
        Provider<AuthService>(
          create: (ctx) => AuthService(users: ctx.read<UserService>()),
        ),

        // state (ChangeNotifier)
        ChangeNotifierProvider<AuthProvider>(
          create: (ctx) => AuthProvider(
            auth: ctx.read<AuthService>(),
            users: ctx.read<UserService>(),
            notifications: ctx.read<NotificationService>(),
          ),
        ),
        ChangeNotifierProvider<LocationProvider>(
          create: (ctx) => LocationProvider(ctx.read<LocationService>()),
        ),
        ChangeNotifierProxyProvider<AuthProvider, EventProvider>(
          create: (ctx) => EventProvider(ctx.read<EventService>()),
          update: (_, auth, previous) => previous!..bindUser(auth.uid),
        ),
        ChangeNotifierProxyProvider<AuthProvider, RegistrationProvider>(
          create: (ctx) => RegistrationProvider(
            service: ctx.read<RegistrationService>(),
            notifications: ctx.read<NotificationService>(),
            certificates: ctx.read<CertificateService>(),
          ),
          update: (_, auth, previous) => previous!..bindUser(auth.uid),
        ),
        ChangeNotifierProvider<CalendarProvider>(
          create: (ctx) => CalendarProvider(ctx.read<CalendarService>()),
        ),
        ChangeNotifierProvider<OrganizerProvider>(
          create: (ctx) => OrganizerProvider(
            events: ctx.read<EventService>(),
            registrations: ctx.read<RegistrationService>(),
            reports: ctx.read<ReportExportService>(),
          ),
        ),

        // derived state
        // Recommendations + timetable are recomputed whenever any input changes.
        ProxyProvider4<AuthProvider, EventProvider, RegistrationProvider,
            LocationProvider, PersonalizationState>(
          update: (_, auth, events, regs, location, __) =>
              PersonalizationState.compute(
            auth: auth,
            events: events,
            registrations: regs,
            location: location,
          ),
        ),
      ],
      child: child,
    );
  }
}
