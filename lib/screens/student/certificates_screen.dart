import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/feedback.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/event_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';
import '../../models/registration.dart';

/// All certificates the student has earned (attended + issued by organizer).
class CertificatesScreen extends StatelessWidget {
  const CertificatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final regs = context.watch<RegistrationProvider>();
    final list = regs.certificates;

    return Scaffold(
      appBar: AppBar(title: const Text('My certificates')),
      body: regs.isLoading
          ? const LoadingView()
          : list.isEmpty
              ? const EmptyState(
                  icon: Icons.workspace_premium_outlined,
                  title: 'No certificates yet',
                  message:
                      'Attend an event and scan your QR. Your certificate appears here once the organizer issues it.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: list.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, i) {
                    final reg = list[i];
                    return EventCard(
                      event: reg.eventSnapshot,
                      badge:
                          StatusBadge.registration(RegistrationStatus.attended),
                      onTap: () =>
                          runGuarded(() => regs.downloadCertificate(reg)),
                      footer: AppButton(
                        label: 'Download PDF',
                        icon: Icons.download_rounded,
                        variant: AppButtonVariant.secondary,
                        isLoading: regs.isBusy,
                        onPressed: () =>
                            runGuarded(() => regs.downloadCertificate(reg)),
                      ),
                    );
                  },
                ),
    );
  }
}
