import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import 'auth_scaffold.dart';

/// Sign in. Role (student / organizer) is read from the profile, so no
/// User/Admin toggle is needed here (fewer taps, fewer wrong-role errors).
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.onSwitch});

  final VoidCallback onSwitch;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    await runGuarded(() => auth.signIn(_email.text, _password.text));
  }

  Future<void> _forgotPassword() async {
    final error = Validators.email(_email.text);
    if (error != null) {
      showSnack('Enter your email above first, then tap "Forgot password".',
          isError: true);
      return;
    }
    final auth = context.read<AuthProvider>();
    await runGuarded(
      () => auth.sendPasswordReset(_email.text),
      successMessage: 'Password reset email sent. Check your inbox.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthProvider, bool>((a) => a.isBusy);

    return AuthScaffold(
      title: 'Sign in to\nyour account',
      form: Form(
        key: _formKey,
        child: Column(
          children: [
            AppTextField(
              label: 'Email',
              controller: _email,
              hint: 'you@student.uitm.edu.my',
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Password',
              controller: _password,
              prefixIcon: Icons.lock_outline,
              obscure: true,
              textInputAction: TextInputAction.done,
              validator: Validators.password,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: busy ? null : _forgotPassword,
                child: Text('Forgot password?', style: AppText.link),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(label: 'Sign In', isLoading: busy, onPressed: _submit),
            const SizedBox(height: AppSpacing.lg),
            GoogleSignInSection(
              label: 'Sign in with Google',
              enabled: !busy,
              onPressed: () {
                final auth = context.read<AuthProvider>();
                runGuarded(() => auth.signInWithGoogle());
              },
            ),
          ],
        ),
      ),
      footer: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Don't have an account?", style: AppText.bodyMuted),
          TextButton(
            onPressed: widget.onSwitch,
            child: Text('Sign Up', style: AppText.link),
          ),
        ],
      ),
    );
  }
}
