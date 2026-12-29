import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../core/errors/error_messages.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/event_model.dart';
import '../../providers/event_provider.dart';
import '../../providers/organizer_provider.dart';
import '../../widgets/state_views.dart';

/// QR attendance scanner (camera).
///
/// HCI feedback for every scan: big green/red banner + vibration, then the
/// scanner re-arms itself so the organizer can scan the next student with
/// one hand and without pressing anything.
///
/// Anti-proxy checks live in RegistrationService.checkIn (token, event match,
/// check-in window, duplicate scan).
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key, required this.eventId});

  final String eventId;

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScanResult {
  const _ScanResult(this.ok, this.message);

  final bool ok;
  final String message;
}

class _ScannerScreenState extends State<ScannerScreen> {
  final MobileScannerController _controller =
      MobileScannerController(formats: const [BarcodeFormat.qrCode]);

  bool _busy = false;
  _ScanResult? _result;
  int _checkedIn = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture, EventModel event) async {
    if (_busy) return;
    final raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw == null) return;

    _busy = true;
    final organizer = context.read<OrganizerProvider>();
    try {
      final reg = await organizer.checkIn(event, raw);
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      setState(() {
        _checkedIn++;
        _result = _ScanResult(true, '${reg.userName} checked in');
      });
    } catch (e) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() => _result = _ScanResult(false, ErrorMessages.from(e)));
    }

    // Keep the banner visible, then re-arm for the next student.
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;
    setState(() => _result = null);
    _busy = false;
  }

  @override
  Widget build(BuildContext context) {
    final event = context
        .select<EventProvider, EventModel?>((p) => p.byId(widget.eventId));

    if (event == null) {
      return Scaffold(
        appBar: AppBar(),
        body:
            const EmptyState(icon: Icons.event_busy, title: 'Event not found'),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.lg),
              child: Text('$_checkedIn scanned',
                  style: AppText.subtitle.copyWith(color: Colors.white)),
            ),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (capture) => _onDetect(capture, event),
          ),
          // Targeting frame.
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: AppSpacing.xl,
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_result != null) _ResultBanner(result: _result!),
                  if (_result == null)
                    Text('Point the camera at the student\'s QR code',
                        style: AppText.body.copyWith(color: Colors.white)),
                  const SizedBox(height: AppSpacing.lg),
                  // 56dp torch button in the bottom thumb zone.
                  IconButton.filled(
                    iconSize: 28,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(56, 56),
                      backgroundColor: Colors.white24,
                    ),
                    tooltip: 'Toggle flashlight',
                    onPressed: _controller.toggleTorch,
                    icon: const Icon(Icons.flashlight_on_outlined,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultBanner extends StatelessWidget {
  const _ResultBanner({required this.result});

  final _ScanResult result;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: result.ok ? AppColors.success : AppColors.error,
        borderRadius: AppRadius.card,
      ),
      child: Row(
        children: [
          Icon(result.ok ? Icons.check_circle : Icons.error,
              color: Colors.white, size: 32),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(result.message,
                style: AppText.subtitle
                    .copyWith(color: Colors.white, fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
