import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';

/// EventifyU mark: orange rounded square with a dark "e" (dark because white
/// on this orange is only 2.95:1).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'EventifyU logo',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(size * 0.28),
        ),
        child: Text(
          'e',
          style: GoogleFonts.inter(
            fontSize: size * 0.62,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            color: AppColors.onPrimary,
            height: 1,
          ),
        ),
      ),
    );
  }
}
