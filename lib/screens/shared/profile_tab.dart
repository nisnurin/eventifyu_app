import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/feedback.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/detail_row.dart';
import '../../widgets/section_header.dart';

/// Profile for BOTH roles (Figma had separate, near-identical student and admin
/// profile / settings screens - merged into one, role-specific rows only).
///
/// Thumb zone: Sign out is the LAST item and is a quiet red text button with a
/// confirmation dialog (rare + destructive = out of the way, protected).
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.primary,
                child: Text(
                  user.displayName.isEmpty
                      ? '?'
                      : user.displayName[0].toUpperCase(),
                  style: AppText.headline.copyWith(color: AppColors.onPrimary),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.displayName, style: AppText.title),
                    Text(user.email, style: AppText.bodyMuted),
                    Text(user.role.label, style: AppText.link),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          if (user.isStudent) ...[
            AppCard(
              child: Column(
                children: [
                  DetailRow(label: 'Student ID', value: user.studentId),
                  DetailRow(label: 'Phone number', value: user.phone),
                  DetailRow(label: 'Faculty', value: user.faculty),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionHeader('Interests',
                subtitle: user.interests.isEmpty
                    ? 'None yet - add some to improve recommendations'
                    : null),
            if (user.interests.isNotEmpty)
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final i in user.interests)
                    Chip(label: Text(i, style: AppText.caption)),
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
            _NavTile(
              icon: Icons.tune_rounded,
              label: 'Edit profile, interests and free time',
              onTap: () => Navigator.pushNamed(context, AppRoutes.profileSetup),
            ),
            const SizedBox(height: AppSpacing.md),
            _NavTile(
              icon: Icons.workspace_premium_outlined,
              label: 'My certificates',
              onTap: () => Navigator.pushNamed(context, AppRoutes.certificates),
            ),
          ],
          const SizedBox(height: AppSpacing.xxl),
          Center(
            child: AppButton(
              label: 'Sign out',
              icon: Icons.logout,
              variant: AppButtonVariant.danger,
              expand: false,
              onPressed: () async {
                final authProvider = context.read<AuthProvider>();
                final ok = await confirmDialog(
                  context,
                  title: 'Sign out?',
                  message:
                      'You will need to sign in again to see your tickets.',
                  confirmLabel: 'Sign out',
                  isDestructive: true,
                );
                if (ok) await runGuarded(authProvider.signOut);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile(
      {required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(label, style: AppText.subtitle)),
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
