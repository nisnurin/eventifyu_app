import 'package:material_ui/material_ui.dart';

import '../algorithms/recommendation_engine.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/formatters.dart';
import '../models/event_model.dart';
import 'app_card.dart';
import 'event_thumbnail.dart';

/// Standard event row used in Home list, My Events, Timetable and Organizer
/// dashboard (one widget, four screens - DRY).
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
    this.distanceKm,
    this.badge,
    this.footer,
  });

  final EventModel event;
  final VoidCallback onTap;
  final double? distanceKm;

  /// Optional status widget (e.g. StatusBadge) shown under the venue.
  final Widget? badge;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final venueLine = distanceKm == null
        ? event.venueName
        : '${event.venueName}  -  ${AppFormat.distance(distanceKm!)}';

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EventThumbnail(
                  category: event.category, imageUrl: event.imageUrl),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.subtitle),
                    const SizedBox(height: 2),
                    Text(
                      '${AppFormat.date(event.startTime)}  -  ${AppFormat.time(event.startTime)}',
                      style: AppText.caption
                          .copyWith(color: AppColors.primaryDark),
                    ),
                    const SizedBox(height: 2),
                    Text(venueLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption),
                    if (badge != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      badge!,
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
          if (footer != null) ...[
            const SizedBox(height: AppSpacing.md),
            footer!,
          ],
        ],
      ),
    );
  }
}

/// Wide card for the horizontal "Recommended for you" carousel.
/// Shows the match % and WHY it was recommended (explainable AI).
class RecommendedEventCard extends StatelessWidget {
  const RecommendedEventCard({
    super.key,
    required this.scored,
    required this.onTap,
  });

  final ScoredEvent scored;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final e = scored.event;
    return SizedBox(
      width: 260,
      child: AppCard(
        onTap: onTap,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                EventThumbnail(
                  category: e.category,
                  imageUrl: e.imageUrl,
                  width: 260,
                  height: 96,
                  radius: AppRadius.lg,
                ),
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: AppRadius.pill,
                    ),
                    child: Text(
                      '${AppFormat.percent(scored.score)} match',
                      style: AppText.caption.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.subtitle),
                  const SizedBox(height: 2),
                  Text(
                    '${AppFormat.date(e.startTime)}  -  ${AppFormat.time(e.startTime)}',
                    style:
                        AppText.caption.copyWith(color: AppColors.primaryDark),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    scored.reasons.isEmpty
                        ? 'Popular on campus'
                        : scored.reasons.first,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
