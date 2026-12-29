import 'package:material_ui/material_ui.dart';

import 'sign_in_screen.dart';
import 'sign_up_screen.dart';

/// Switches between Sign in and Sign up WITHOUT pushing routes (see AppRoot).
class AuthFlowScreen extends StatefulWidget {
  const AuthFlowScreen({super.key, this.startOnSignUp = false});

  final bool startOnSignUp;

  @override
  State<AuthFlowScreen> createState() => _AuthFlowScreenState();
}

class _AuthFlowScreenState extends State<AuthFlowScreen> {
  late bool _signUp = widget.startOnSignUp;

  void _toggle() => setState(() => _signUp = !_signUp);

  @override
  Widget build(BuildContext context) => _signUp
      ? SignUpScreen(onSwitch: _toggle)
      : SignInScreen(onSwitch: _toggle);
}
