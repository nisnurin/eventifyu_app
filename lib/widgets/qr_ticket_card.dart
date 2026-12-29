import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';

/// Ticket look from the Evenro template: orange frame around a white inner
/// card that holds the attendance QR.
class QrTicketCard extends StatelessWidget {
  const QrTicketCard({super.key, required this.data});

  final String data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.card,
        ),
        child: Column(
          children: [
            Text('Attendance QR', style: AppText.title),
            const SizedBox(height: AppSpacing.xs),
            Text('Show this to the organizer when the event starts.',
                style: AppText.bodyMuted, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            // White background + quiet zone so scanners read it in any theme.
            QrImageView(
              data: data,
              size: 200,
              backgroundColor: Colors.white,
              semanticsLabel: 'Attendance QR code',
            ),
          ],
        ),
      ),
    );
  }
}
