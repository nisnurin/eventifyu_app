import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';

/// Event picture, or a category-icon placeholder when there is no image
/// (replaces the grey "Image Placeholder" boxes in the Figma).
class EventThumbnail extends StatelessWidget {
  const EventThumbnail({
    super.key,
    required this.category,
    this.imageUrl,
    this.width = AppSizes.thumbnail,
    this.height = AppSizes.thumbnail,
    this.radius = AppRadius.md,
  });

  final String category;
  final String? imageUrl;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    // Decorative: the event title is always read next to the picture.
    final placeholder = ExcludeSemantics(
      child: Container(
        width: width,
        height: height,
        color: AppColors.primarySoft,
        child: Icon(
          EventCategories.iconFor(category),
          color: AppColors.primary,
          size: (height < width ? height : width) * 0.45,
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: (imageUrl == null || imageUrl!.trim().isEmpty)
          ? placeholder
          : Image.network(
              imageUrl!,
              width: width,
              height: height,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => placeholder,
            ),
    );
  }
}
