import 'package:material_ui/material_ui.dart';

import '../errors/error_messages.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Global messenger key (attached to MaterialApp) so feedback can be shown
/// from providers / after navigation without a BuildContext.
final GlobalKey<ScaffoldMessengerState> rootMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// HCI: visibility of system status - every action gives visible feedback.
void showSnack(String message, {bool isError = false}) {
  final messenger = rootMessengerKey.currentState;
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.error : AppColors.textPrimary,
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message,
                  style: AppText.body.copyWith(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
}

/// HCI: error prevention - confirm destructive / irreversible actions.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  bool isDestructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title, style: AppText.title),
      content: Text(message, style: AppText.body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(
            foregroundColor:
                isDestructive ? AppColors.error : AppColors.primaryDark,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Runs an async action, shows a success or error snackbar, returns true on
/// success. One try/catch for the whole app instead of one per button (DRY).
Future<bool> runGuarded(
  Future<void> Function() action, {
  String? successMessage,
}) async {
  try {
    await action();
    if (successMessage != null) showSnack(successMessage);
    return true;
  } catch (e) {
    showSnack(ErrorMessages.from(e), isError: true);
    return false;
  }
}
