import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../services/local_prefs_service.dart';
import '../auth/auth_flow_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../organizer/organizer_shell.dart';
import '../student/profile_setup_screen.dart';
import '../student/student_shell.dart';
import 'splash_screen.dart';

/// Declarative "auth gate": decides which screen to show from state alone.
///
///   loading / splash timer  -> Splash
///   signed out, first run   -> Onboarding
///   signed out              -> Sign in / Sign up
///   organizer               -> Organizer shell
///   student, no profile yet -> Profile setup (interests, categories, free time)
///   student                 -> Student shell
///
/// Q&A: "Why no Navigator.push for login?" Pushing screens leaves old routes
/// on the stack (back button returns to login after signing in). Swapping the
/// root widget from state removes that whole class of bugs, and sign-out
/// automatically returns to the sign-in screen.
class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  /// CSC660 splash rule: show the splash for under 2 seconds.
  static const _minSplash = Duration(milliseconds: 1500);

  bool _splashDone = false;
  bool _onboardingSeen = false;
  bool _startOnSignUp = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final prefs = context.read<LocalPrefsService>();
    final results = await Future.wait([
      prefs.isOnboardingSeen(),
      Future<void>.delayed(_minSplash),
    ]);
    if (!mounted) return;
    setState(() {
      _onboardingSeen = results.first as bool;
      _splashDone = true;
    });
  }

  Future<void> _finishOnboarding({required bool toSignUp}) async {
    await context.read<LocalPrefsService>().markOnboardingSeen();
    if (!mounted) return;
    setState(() {
      _onboardingSeen = true;
      _startOnSignUp = toSignUp;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!_splashDone || auth.status == AuthStatus.loading) {
      return const SplashScreen();
    }

    if (auth.status == AuthStatus.signedOut) {
      return _onboardingSeen
          ? AuthFlowScreen(startOnSignUp: _startOnSignUp)
          : OnboardingScreen(onFinished: _finishOnboarding);
    }

    final user = auth.user!;
    if (user.isOrganizer) return const OrganizerShell();
    if (!user.profileSetupDone) {
      return const ProfileSetupScreen(isInitialSetup: true);
    }
    return const StudentShell();
  }
}
