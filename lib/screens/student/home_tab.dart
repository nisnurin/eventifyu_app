import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/scoring_config.dart';
import '../../core/errors/error_messages.dart';
import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/feedback.dart';
import '../../models/registration.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/personalization_state.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/app_chip.dart';
import '../../widgets/event_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';

/// Home: search, category + Nearby filters, "Recommended for you" carousel,
/// and the full event list.
///
/// Home: search, category and Nearby filters, a "Recommended for you" carousel
/// (match % plus the reason) and the full event list. The Figma bell was
/// removed because it had no destination.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  Future<void> _toggleNearby(BuildContext context) async {
    final events = context.read<EventProvider>();
    final location = context.read<LocationProvider>();

    if (events.nearbyOnly) {
      events.setNearbyOnly(false);
      return;
    }
    if (!location.hasLocation) {
      final ok = await runGuarded(location.refresh);
      if (!ok) return;
    }
    events.setNearbyOnly(true);
  }

  @override
  Widget build(BuildContext context) {
    final events = context.watch<EventProvider>();
    final location = context.watch<LocationProvider>();
    final regs = context.watch<RegistrationProvider>();
    final personal = context.watch<PersonalizationState>();
    final user = context.select<AuthProvider, String>(
        (a) => a.user?.displayName.split(' ').first ?? '');

    final list = events.filtered(origin: location.coordinates);
    final showRecommended = events.category == EventCategories.all &&
        events.query.trim().isEmpty &&
        !events.nearbyOnly &&
        personal.ranked.isNotEmpty;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
              decoration: const BoxDecoration(
                gradient: AppColors.headerGradient,
                borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(AppRadius.xl)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hi, $user',
                      style: AppText.headline.copyWith(color: Colors.white)),
                  Text('Find your next campus event',
                      style: AppText.bodyMuted.copyWith(color: Colors.white70)),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    onChanged: events.setQuery,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      hintText: 'Search events, venues, topics',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.lg),
                  child: AppChip(
                    label: location.status == LocationStatus.loading
                        ? 'Locating...'
                        : 'Nearby',
                    icon: Icons.near_me_rounded,
                    selected: events.nearbyOnly,
                    onTap: () => _toggleNearby(context),
                  ),
                ),
                Expanded(
                  child: ChipRow(
                    options: const [
                      EventCategories.all,
                      ...EventCategories.list
                    ],
                    selected: events.category,
                    onSelected: events.setCategory,
                    iconFor: (c) => c == EventCategories.all
                        ? null
                        : EventCategories.iconFor(c),
                  ),
                ),
              ],
            ),
          ),
          if (events.isLoading)
            const SliverFillRemaining(child: LoadingView())
          else if (events.error != null)
            SliverFillRemaining(
              child: ErrorState(message: ErrorMessages.from(events.error!)),
            )
          else ...[
            if (showRecommended)
              SliverToBoxAdapter(
                child: _RecommendedSection(personal: personal),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                child: SectionHeader(
                  events.nearbyOnly
                      ? 'Within ${ScoringConfig.nearbyRadiusKm.round()} km'
                      : 'All events',
                  subtitle: '${list.length} found',
                ),
              ),
            ),
            if (list.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No events found',
                  message: events.nearbyOnly
                      ? 'Nothing within ${ScoringConfig.nearbyRadiusKm.round()} km. Turn off "Nearby" to see all events.'
                      : 'Try a different category or search word.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
                sliver: SliverList.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, i) {
                    final e = list[i];
                    final reg = regs.forEvent(e.id);
                    final active = reg != null &&
                        reg.status != RegistrationStatus.cancelled;
                    return EventCard(
                      event: e,
                      distanceKm: location.distanceKmTo(e),
                      badge: active
                          ? StatusBadge.registration(reg.status)
                          : StatusBadge.capacity(e),
                      onTap: () => Navigator.pushNamed(
                          context, AppRoutes.eventDetail,
                          arguments: e.id),
                    );
                  },
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _RecommendedSection extends StatelessWidget {
  const _RecommendedSection({required this.personal});

  final PersonalizationState personal;

  @override
  Widget build(BuildContext context) {
    final top = personal.ranked.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
          child: SectionHeader('Recommended for you',
              subtitle: 'Ranked by your interests, categories and history'),
        ),
        SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.screen,
            itemCount: top.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (_, i) => RecommendedEventCard(
              scored: top[i],
              onTap: () => Navigator.pushNamed(context, AppRoutes.eventDetail,
                  arguments: top[i].event.id),
            ),
          ),
        ),
        const Divider(height: AppSpacing.xl, color: AppColors.border),
      ],
    );
  }
}
