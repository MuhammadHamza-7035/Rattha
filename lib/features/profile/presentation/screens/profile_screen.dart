import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/l10n/badge_labels.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/badge_medal.dart';
import 'package:rattha/core/widgets/r_avatar.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/core/widgets/r_progress_bar.dart';
import 'package:rattha/core/widgets/r_segmented.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/profile/domain/profile_stats.dart';
import 'package:rattha/features/profile/presentation/profile_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final overview = ref.watch(profileOverviewProvider);
    final badges = ref.watch(profileBadgesProvider);
    return Scaffold(
      backgroundColor: context.colors.screen,
      body: SafeArea(
        child: overview.when(
          loading: () => Center(
            child: Icon(Icons.hourglass_empty, color: context.colors.muted),
          ),
          error: (error, stack) => Center(
            child: IconButton(
              onPressed: () => ref.invalidate(profileOverviewProvider),
              tooltip: MaterialLocalizations.of(context)
                  .refreshIndicatorSemanticLabel,
              icon: const Icon(Icons.refresh),
            ),
          ),
          data: (profile) {
            final badgeItems = badges.asData?.value ?? const <BadgeProgress>[];
            final xpText = l10n.homeXpOfLevel(
              NumberFormat.decimalPattern(l10n.localeName)
                  .format(profile.xpInLevel),
              NumberFormat.decimalPattern(l10n.localeName)
                  .format(profile.xpForNextLevel),
            );
            return SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RCard(
                    variant: RCardVariant.tonal,
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            RAvatar(avatarId: profile.avatarId, size: 64),
                            const SizedBox(height: 7),
                            Text(
                              profile.displayName ?? l10n.profileGuestName,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 8),
                            RPill(
                              label: l10n.profileLevel(profile.level),
                              kind: RPillKind.amber,
                            ),
                            const SizedBox(height: 10),
                            RProgressBar(
                              value: profile.xpForNextLevel == 0
                                  ? 1
                                  : profile.xpInLevel / profile.xpForNextLevel,
                              semanticLabel: xpText,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              xpText,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: context.colors.muted),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              l10n.profileJoined(
                                DateFormat.yMMMMd(l10n.localeName)
                                    .format(profile.joinedAt),
                              ),
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: context.colors.muted),
                            ),
                          ],
                        ),
                        PositionedDirectional(
                          top: 0,
                          end: 0,
                          child: Row(
                            children: [
                              if (!profile.isGuest)
                                RIconButton(
                                  icon: Icons.edit,
                                  semanticLabel: l10n.editProfileTitle,
                                  onPressed: () => context.pushNamed(
                                    AppRouteNames.editProfile,
                                  ),
                                ),
                              RIconButton(
                                icon: Icons.settings,
                                semanticLabel: l10n.profileSettings,
                                onPressed: () =>
                                    context.pushNamed(AppRouteNames.settings),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _ProfileMetric(
                          icon: Icons.local_fire_department,
                          value: '${profile.currentStreak}',
                          label: l10n.profileCurrentStreak,
                          trailing: l10n.profileBestStreak(profile.bestStreak),
                          accent: context.colors.streak,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ProfileMetric(
                          icon: Icons.style_outlined,
                          value: '${profile.cardsReviewed}',
                          label: l10n.profileCardsReviewed,
                          trailing: null,
                          accent: context.colors.teal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  RCard(
                    padding: const EdgeInsetsDirectional.all(12),
                    child: Row(
                      children: [
                        Icon(Icons.bolt, color: context.colors.amber),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.profileTotalXp,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text(
                          NumberFormat.decimalPattern(l10n.localeName)
                              .format(profile.totalXp),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.profileShowcase,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 7),
                  _ShowcaseRow(
                    badgeIds: profile.showcaseBadgeIds,
                    badges: badgeItems,
                  ),
                  const SizedBox(height: 12),
                  RCard(
                    padding: EdgeInsetsDirectional.zero,
                    child: Column(
                      children: [
                        _ProfileLink(
                          icon: Icons.bar_chart,
                          title: l10n.profileStats,
                          onTap: () => context.pushNamed(AppRouteNames.stats),
                        ),
                        _ProfileLink(
                          icon: Icons.emoji_events_outlined,
                          title: l10n.profileBadges,
                          onTap: () => context.pushNamed(AppRouteNames.badges),
                        ),
                        if (profile.isGuest)
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              12,
                              4,
                              12,
                              10,
                            ),
                            child: _GuestSignInCard(
                              onTap: () =>
                                  context.pushNamed(AppRouteNames.account),
                            ),
                          )
                        else
                          _ProfileLink(
                            icon: Icons.people_outline,
                            title: l10n.profileFriends,
                            onTap: () =>
                                context.pushNamed(AppRouteNames.friends),
                          ),
                        _ProfileLink(
                          icon: Icons.settings_outlined,
                          title: l10n.profileSettings,
                          onTap: () =>
                              context.pushNamed(AppRouteNames.settings),
                          last: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class ProfileStatsScreen extends ConsumerStatefulWidget {
  const ProfileStatsScreen({super.key});

  @override
  ConsumerState<ProfileStatsScreen> createState() => _ProfileStatsScreenState();
}

class _ProfileStatsScreenState extends ConsumerState<ProfileStatsScreen> {
  int _rangeDays = 7;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stats = ref.watch(profileStatsProvider);
    final currentStreak =
        ref.watch(profileOverviewProvider).asData?.value.currentStreak ?? 0;
    return Scaffold(
      backgroundColor: context.colors.screen,
      body: SafeArea(
        child: stats.when(
          loading: () => Center(
            child: Icon(Icons.hourglass_empty, color: context.colors.muted),
          ),
          error: (error, stack) => Center(
            child: IconButton(
              onPressed: () => ref.invalidate(profileStatsProvider),
              tooltip: MaterialLocalizations.of(context)
                  .refreshIndicatorSemanticLabel,
              icon: const Icon(Icons.refresh),
            ),
          ),
          data: (snapshot) {
            final now = DateTime.now();
            final reviews = const BuildReviewsPerDay()(
              snapshot.reviews,
              now: now,
              days: _rangeDays,
            );
            final calendar = const BuildStreakCalendar()(
              snapshot.reviews,
              now: now,
            );
            final retention = const CalculateRetentionRate()(
              snapshot.reviews,
              now: now,
            );
            final maturity = const BreakDownCardMaturity()(snapshot.cards);
            final weakTags = const GetWeakTags()(snapshot.reviews, now: now);
            return SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RTopBar(
                    title: l10n.profileStatsTitle,
                    onBack: () => context.pop(),
                  ),
                  RCard(
                    margin: const EdgeInsetsDirectional.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.profileReviewsPerDay,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 145,
                              child: RSegmented(
                                segments: [
                                  l10n.profileDaysToggle(7),
                                  l10n.profileDaysToggle(30),
                                ],
                                selectedIndex: _rangeDays == 7 ? 0 : 1,
                                onChanged: (index) => setState(
                                  () => _rangeDays = index == 0 ? 7 : 30,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 150,
                          child: _ReviewsBarChart(
                            reviews: reviews,
                            rangeDays: _rangeDays,
                          ),
                        ),
                      ],
                    ),
                  ),
                  RCard(
                    margin: const EdgeInsetsDirectional.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.profileStreakCalendar,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.local_fire_department,
                                  color: context.colors.streak,
                                  size: 18,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  l10n.profileStreakDays(currentStreak),
                                  style: TextStyle(
                                    color: context.colors.streak,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        _StreakHeatmap(days: calendar),
                      ],
                    ),
                  ),
                  RCard(
                    margin: const EdgeInsetsDirectional.only(bottom: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.profileRetentionRate,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.profileRetentionTarget,
                                style: TextStyle(
                                  color: context.colors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 58,
                          height: 58,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: retention,
                                strokeWidth: 7,
                                backgroundColor: context.colors.elevated,
                                valueColor: AlwaysStoppedAnimation(
                                  context.colors.ansGood,
                                ),
                              ),
                              Text(
                                l10n.profileRetentionPercent(
                                  (retention * 100).round(),
                                ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  RCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.profileCardMaturity,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _MaturityBar(breakdown: maturity),
                        const SizedBox(height: 8),
                        _MaturityLegend(breakdown: maturity),
                      ],
                    ),
                  ),
                  RCard(
                    margin: const EdgeInsetsDirectional.only(top: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.profileWeakTags,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (weakTags.isEmpty)
                          Text(
                            l10n.profileWeakTagsEmpty,
                            style: TextStyle(
                              fontSize: 12,
                              color: context.colors.muted,
                            ),
                          )
                        else
                          for (
                            var index = 0;
                            index < weakTags.length;
                            index++
                          ) ...[
                            if (index > 0) const SizedBox(height: 12),
                            _WeakTagRow(tag: weakTags[index]),
                          ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class BadgesGalleryScreen extends ConsumerWidget {
  const BadgesGalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final overview = ref.watch(profileOverviewProvider);
    final badges = ref.watch(profileBadgesProvider);
    return Scaffold(
      backgroundColor: context.colors.screen,
      body: SafeArea(
        child: badges.when(
          loading: () => Center(
            child: Icon(Icons.hourglass_empty, color: context.colors.muted),
          ),
          error: (error, stack) => Center(
            child: IconButton(
              onPressed: () => ref.invalidate(profileBadgesProvider),
              tooltip: MaterialLocalizations.of(context)
                  .refreshIndicatorSemanticLabel,
              icon: const Icon(Icons.refresh),
            ),
          ),
          data: (items) {
            final selected =
                overview.asData?.value.showcaseBadgeIds ?? const [];
            return SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RTopBar(
                    title: l10n.profileBadgesTitle,
                    onBack: () => context.pop(),
                    actions: [
                      RPill(label: l10n.profileShowcaseCount(selected.length)),
                    ],
                  ),
                  for (final badge in items) ...[
                    const SizedBox(height: 8),
                    _BadgeProgressCard(
                      badge: badge,
                      pinned:
                          _selectedBadgeId(selected, badge.familyId) != null,
                      canPin: badge.earnedTier != null,
                      selectedCount: selected.length,
                      onToggle: () async {
                        final selectedId = _selectedBadgeId(
                          selected,
                          badge.familyId,
                        );
                        final next = toggleShowcaseBadge(
                          selected,
                          selectedId ?? _badgeId(badge),
                        );
                        await ref
                            .read(profileRepositoryProvider)
                            .saveShowcaseBadgeIds(next);
                        ref.invalidate(profileOverviewProvider);
                      },
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProfileMetric extends StatelessWidget {
  const _ProfileMetric({
    required this.icon,
    required this.value,
    required this.label,
    this.trailing,
    required this.accent,
  });

  final IconData icon;
  final String value;
  final String label;
  final String? trailing;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return RCard(
      padding: const EdgeInsetsDirectional.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: accent),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
          if (trailing != null)
            Text(
              trailing!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: context.colors.muted),
            ),
        ],
      ),
    );
  }
}

class _ShowcaseRow extends StatelessWidget {
  const _ShowcaseRow({required this.badgeIds, required this.badges});

  final List<String> badgeIds;
  final List<BadgeProgress> badges;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (badgeIds.isEmpty) {
      return RCard(
        padding: const EdgeInsetsDirectional.all(12),
        child: Text(
          l10n.profileEmptyShowcase,
          style: TextStyle(color: context.colors.muted),
        ),
      );
    }
    return Row(
      children: [
        for (var index = 0; index < badgeIds.length; index++) ...[
          if (index > 0) const SizedBox(width: 7),
          Expanded(
            child: _ShowcaseBadge(badgeId: badgeIds[index], badges: badges),
          ),
        ],
      ],
    );
  }
}

class _ShowcaseBadge extends StatelessWidget {
  const _ShowcaseBadge({required this.badgeId, required this.badges});

  final String badgeId;
  final List<BadgeProgress> badges;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final parts = badgeId.split(':');
    final familyId = parts.first;
    final tierName = parts.length > 1 ? parts[1] : 'bronze';
    final tier = _medalTier(tierName);
    final matching = badges.where((entry) => entry.familyId == familyId);
    final family = matching.isEmpty ? null : matching.first;
    return RCard(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: 8,
        horizontal: 5,
      ),
      child: Column(
        children: [
          BadgeMedal(tier: tier, familyId: familyId, size: 38),
          const SizedBox(height: 4),
          Text(
            badgeTierLabel(l10n, tierName),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
          ),
          if (family != null)
            Text(
              badgeFamilyLabel(l10n, family.familyId),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: context.colors.muted),
            ),
        ],
      ),
    );
  }
}

class _GuestSignInCard extends StatelessWidget {
  const _GuestSignInCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: RCard(
          variant: RCardVariant.amber,
          child: Row(
            children: [
              Icon(Icons.person_add_alt_1, color: context.colors.amberInk),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.profileGuestSignInTitle,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    Text(
                      l10n.profileGuestSignInBody,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                l10n.profileSignInAction,
                style: TextStyle(
                  color: context.colors.amberInk,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileLink extends StatelessWidget {
  const _ProfileLink({
    required this.icon,
    required this.title,
    required this.onTap,
    this.last = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            border: last
                ? null
                : Border(
                    bottom: BorderSide(
                      color: colors.line.withValues(alpha: 0.6),
                    ),
                  ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: colors.teal),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Icon(Icons.chevron_right, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewsBarChart extends StatelessWidget {
  const _ReviewsBarChart({required this.reviews, required this.rangeDays});

  final List<DailyReviewCount> reviews;
  final int rangeDays;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final maxCount = reviews.fold<int>(
      0,
      (max, item) => math.max(max, item.count),
    );
    final chartMax = math.max(1, maxCount).toDouble();
    final locale = AppLocalizations.of(context).localeName;
    return BarChart(
      BarChartData(
        maxY: chartMax,
        minY: 0,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barTouchData: const BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= reviews.length) {
                  return const SizedBox.shrink();
                }
                if (rangeDays == 30 &&
                    index % 5 != 0 &&
                    index != reviews.length - 1) {
                  return const SizedBox.shrink();
                }
                final label = rangeDays == 7
                    ? DateFormat.E(locale).format(reviews[index].day)
                    : '${reviews[index].day.day}';
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    label,
                    style: TextStyle(fontSize: 12, color: colors.muted),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var index = 0; index < reviews.length; index++)
            BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: reviews[index].count.toDouble(),
                  color: index == reviews.length - 1
                      ? colors.amber
                      : colors.mint,
                  width: rangeDays == 7 ? 18 : 6,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(7),
                  ),
                ),
              ],
            ),
        ],
      ),
      duration: const Duration(milliseconds: 180),
    );
  }
}

class _StreakHeatmap extends StatelessWidget {
  const _StreakHeatmap({required this.days});

  final List<StreakCalendarDay> days;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: days.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 14,
        crossAxisSpacing: 3,
        mainAxisSpacing: 3,
      ),
      itemBuilder: (context, index) {
        final day = days[index];
        final fill = switch (day.reviews) {
          0 => colors.elevated,
          1 => colors.mintSoft,
          2 => colors.mint.withValues(alpha: 0.68),
          _ => colors.teal,
        };
        return Semantics(
          label:
              '${DateFormat.MMMd(l10n.localeName).format(day.day)}: '
              '${day.reviews} ${l10n.profileReviewsTooltip}',
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      },
    );
  }
}

class _MaturityBar extends StatelessWidget {
  const _MaturityBar({required this.breakdown});

  final CardMaturityBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final parts = <(int, Color)>[
      (breakdown.newCards, colors.ansEasy),
      (breakdown.learning, colors.ansHard),
      (breakdown.young, colors.mint),
      (breakdown.mature, colors.ansGood),
    ].where((part) => part.$1 > 0).toList();
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 13,
        child: Row(
          children: [
            if (parts.isEmpty)
              Expanded(child: ColoredBox(color: colors.elevated))
            else
              for (final part in parts)
                Expanded(
                  flex: part.$1,
                  child: ColoredBox(color: part.$2),
                ),
          ],
        ),
      ),
    );
  }
}

class _MaturityLegend extends StatelessWidget {
  const _MaturityLegend({required this.breakdown});

  final CardMaturityBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final total = breakdown.total;
    final rows = <(String, int, Color)>[
      (l10n.profileNew, breakdown.newCards, colors.ansEasy),
      (l10n.profileLearning, breakdown.learning, colors.ansHard),
      (l10n.profileYoung, breakdown.young, colors.mint),
      (l10n.profileMature, breakdown.mature, colors.ansGood),
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 5,
      children: [
        for (final row in rows)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: row.$3,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '${row.$1} ${total == 0 ? 0 : (row.$2 * 100 / total).round()}%',
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
      ],
    );
  }
}

class _WeakTagRow extends StatelessWidget {
  const _WeakTagRow({required this.tag});

  final WeakTag tag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final percent = l10n.profileRetentionPercent(tag.retentionPercent);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tag.tag,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    percent,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: colors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              RProgressBar(
                value: tag.retention,
                variant: RProgressVariant.amber,
                semanticLabel: '${tag.tag} $percent',
              ),
              const SizedBox(height: 4),
              Text(
                l10n.profileWeakTagReviews(tag.reviews),
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Semantics(
          button: true,
          label: l10n.profileWeakTagStudySemantics(tag.tag),
          child: RButton(
            label: l10n.profileWeakTagStudy,
            variant: RButtonVariant.secondary,
            expand: false,
            onPressed: () => context.pushNamed(
              AppRouteNames.study,
              queryParameters: {'mode': 'tag', 'tag': tag.tag},
            ),
          ),
        ),
      ],
    );
  }
}

class _BadgeProgressCard extends StatelessWidget {
  const _BadgeProgressCard({
    required this.badge,
    required this.pinned,
    required this.canPin,
    required this.selectedCount,
    required this.onToggle,
  });

  final BadgeProgress badge;
  final bool pinned;
  final bool canPin;
  final int selectedCount;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final currentTier = badge.earnedTier ?? 'bronze';
    final nextTier = badge.nextTier;
    final denominator = badge.nextThreshold == null
        ? 1
        : math.max(1, badge.nextThreshold! - badge.progressFrom);
    final progress = badge.nextThreshold == null
        ? 1.0
        : ((badge.value - badge.progressFrom) / denominator)
              .clamp(0.0, 1.0)
              .toDouble();
    final title = badgeFamilyLabel(l10n, badge.familyId);
    final details = badge.earnedAt == null
        ? (nextTier == null
              ? l10n.profileAllTiersEarned
              : l10n.profileProgress(
                  badge.value,
                  badge.nextThreshold!,
                  badgeTierLabel(l10n, nextTier),
                ))
        : (nextTier == null
              ? l10n.profileEarnedDate(
                  DateFormat.MMMd(l10n.localeName).format(badge.earnedAt!),
                )
              : '${l10n.profileEarnedDate(DateFormat.MMMd(l10n.localeName).format(badge.earnedAt!))} · '
                    '${l10n.profileProgress(badge.value, badge.nextThreshold!, badgeTierLabel(l10n, nextTier))}');
    final canAdd = !pinned && selectedCount < 3;
    return RCard(
      padding: EdgeInsetsDirectional.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: canPin && (pinned || canAdd) ? onToggle : null,
          borderRadius: BorderRadius.circular(context.ratt.radius),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(12),
            child: Row(
              children: [
                BadgeMedal(
                  tier: _medalTier(currentTier),
                  familyId: badge.familyId,
                  size: 42,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        badge.earnedTier == null
                            ? title
                            : '$title · ${badgeTierLabel(l10n, currentTier)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        details,
                        style: TextStyle(fontSize: 12, color: colors.muted),
                      ),
                      const SizedBox(height: 6),
                      RProgressBar(value: progress),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (canPin)
                  RPill(
                    label: pinned ? l10n.profilePinned : l10n.profilePin,
                    kind: pinned ? RPillKind.due : RPillKind.muted,
                  )
                else
                  Icon(Icons.lock_outline, color: colors.muted, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _badgeId(BadgeProgress badge) =>
    '${badge.familyId}:${badge.earnedTier ?? 'bronze'}';

String? _selectedBadgeId(List<String> selected, String familyId) {
  for (final id in selected) {
    if (id.startsWith('$familyId:')) return id;
  }
  return null;
}

BadgeTier _medalTier(String value) => switch (value) {
  'silver' => BadgeTier.silver,
  'gold' => BadgeTier.gold,
  'platinum' => BadgeTier.platinum,
  'diamond' => BadgeTier.diamond,
  _ => BadgeTier.bronze,
};
