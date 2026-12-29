import 'package:material_ui/material_ui.dart';

import '../screens/organizer/event_form_screen.dart';
import '../screens/organizer/event_manage_screen.dart';
import '../screens/organizer/scanner_screen.dart';
import '../screens/student/certificates_screen.dart';
import '../screens/student/confirm_registration_screen.dart';
import '../screens/student/event_detail_screen.dart';
import '../screens/student/profile_setup_screen.dart';
import '../screens/student/registration_detail_screen.dart';

/// Named routes for screens that are PUSHED on top of the main shell.
/// (Login / onboarding / the tab shells are NOT routes: AppRoot swaps them
/// declaratively based on auth state.)
///
/// Every route receives only an ID (String), never a big object, so the
/// screen always reads the latest data from its Provider.
class AppRoutes {
  AppRoutes._();

  static const String eventDetail = '/event';
  static const String confirmRegistration = '/event/confirm';
  static const String registrationDetail = '/registration';
  static const String profileSetup = '/profile/edit';
  static const String certificates = '/certificates';
  static const String eventForm = '/organizer/event/form';
  static const String eventManage = '/organizer/event';
  static const String scanner = '/organizer/scanner';

  static Route<dynamic>? onGenerate(RouteSettings settings) {
    final arg = settings.arguments;
    final Widget page;

    switch (settings.name) {
      case eventDetail:
        page = EventDetailScreen(eventId: arg as String);
      case confirmRegistration:
        page = ConfirmRegistrationScreen(eventId: arg as String);
      case registrationDetail:
        page = RegistrationDetailScreen(registrationId: arg as String);
      case profileSetup:
        page = const ProfileSetupScreen(isInitialSetup: false);
      case certificates:
        page = const CertificatesScreen();
      case eventForm:
        page = EventFormScreen(eventId: arg as String?);
      case eventManage:
        page = EventManageScreen(eventId: arg as String);
      case scanner:
        page = ScannerScreen(eventId: arg as String);
      default:
        return null;
    }
    return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
  }
}
