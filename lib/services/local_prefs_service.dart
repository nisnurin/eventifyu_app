import 'package:shared_preferences/shared_preferences.dart';

/// Tiny on-device flags (not user data): has onboarding been shown?
class LocalPrefsService {
  static const _onboardingKey = 'onboarding_seen';

  Future<bool> isOnboardingSeen() async =>
      (await SharedPreferences.getInstance()).getBool(_onboardingKey) ?? false;

  Future<void> markOnboardingSeen() async =>
      (await SharedPreferences.getInstance()).setBool(_onboardingKey, true);
}
