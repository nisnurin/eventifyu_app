import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_segmented_control.dart';
import '../../widgets/app_text_field.dart';
import 'auth_scaffold.dart';

/// Create account. Keeps the Figma's Student / Organizer toggle here (the one
/// moment the role is actually chosen).
///
/// Q&A: "Can anyone become an organizer?" In this prototype yes, to make the
/// demo easy. In production organizer accounts would need approval (e.g. an
/// admin flag or Firebase custom claim). Listed under Future Enhancements.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, required this.onSwitch});

  final VoidCallback onSwitch;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  UserRole _role = UserRole.student;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    await runGuarded(() => auth.signUp(
          email: _email.text,
          password: _password.text,
          name: _name.text,
          role: _role,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthProvider, bool>((a) => a.isBusy);

    return AuthScaffold(
      title: 'Create new\naccount',
      form: Form(
        key: _formKey,
        child: Column(
          children: [
            AppSegmentedControl<UserRole>(
              options: const {
                UserRole.student: 'Student',
                UserRole.organizer: 'Organizer',
              },
              selected: _role,
              onChanged: (r) => setState(() => _role = r),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Full name',
              controller: _name,
              prefixIcon: Icons.person_outline,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.required(v, 'Name'),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Email',
              controller: _email,
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Password',
              controller: _password,
              hint: 'At least 6 characters',
              prefixIcon: Icons.lock_outline,
              obscure: true,
              textInputAction: TextInputAction.done,
              validator: Validators.password,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
                label: 'Create account', isLoading: busy, onPressed: _submit),
            const SizedBox(height: AppSpacing.lg),
            GoogleSignInSection(
              label: 'Sign up with Google',
              enabled: !busy,
              onPressed: () {
                final auth = context.read<AuthProvider>();
                runGuarded(() => auth.signInWithGoogle(role: _role));
              },
            ),
          ],
        ),
      ),
      footer: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Already have an account?', style: AppText.bodyMuted),
          TextButton(
            onPressed: widget.onSwitch,
            child: Text('Sign In', style: AppText.link),
          ),
        ],
      ),
    );
  }
}
