import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_logo.dart';

/// Shared layout for Sign in and Sign up (they were two near-identical
/// screens in the Figma). Only the title, form and footer differ.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.form,
    required this.footer,
  });

  final String title;
  final Widget form;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Scrollable so the keyboard never causes "bottom overflowed by X px"
        // (same rule as CSC660 section 4.0).
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppLogo(size: 56),
              const SizedBox(height: AppSpacing.lg),
              Text(title, style: AppText.headline),
              const SizedBox(height: AppSpacing.xl),
              form,
              const SizedBox(height: AppSpacing.lg),
              Center(child: footer),
            ],
          ),
        ),
      ),
    );
  }
}

/// "or continue with" divider + Google button.
class GoogleSignInSection extends StatelessWidget {
  const GoogleSignInSection({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text('or', style: AppText.caption),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: enabled ? onPressed : null,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, AppSizes.buttonHeight),
              side: const BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.field),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Stand-in glyph. Replace with the official Google "G" asset
                // to follow Google's branding guidelines.
                Text('G',
                    style:
                        AppText.title.copyWith(color: const Color(0xFF4285F4))),
                const SizedBox(width: AppSpacing.md),
                Text(label, style: AppText.subtitle),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
