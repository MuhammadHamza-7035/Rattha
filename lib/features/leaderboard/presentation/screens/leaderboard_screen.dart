import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_avatar.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_chip.dart';
import 'package:rattha/core/widgets/r_segmented.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/friends/friends_providers.dart';
import 'package:rattha/features/leaderboard/domain/leaderboard_models.dart';
import 'package:rattha/features/leaderboard/leaderboard_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screens 21–22 — leaderboard and its guest sign-in-required state.
///
/// Guests see a frosted podium preview; signed-in users get the live board.
/// The board loads 20 rows at a time up to 50 and pins the user's own rank.
class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  static const _pageSize = 20;
  static const _maxEntries = 50;

  final _scrollController = ScrollController();
  final _entries = <LeaderboardEntry>[];
  Set<String> _hidden = const {};

  LeaderboardScope _scope = LeaderboardScope.friends;
  LeaderboardPeriod _period = LeaderboardPeriod.weekly;
  RankBy _rankBy = RankBy.xp;
  LeaderboardCursor? _cursor;
  LeaderboardRank? _myRank;
  LeaderboardFailure? _failure;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = false;
  int _request = 0;
  String? _loadedUid;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureLoaded());
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      _loadMore();
    }
  }

  void _ensureLoaded() {
    final uid = ref.read(currentAuthAccountProvider)?.uid;
    if (uid == null) {
      if (_loadedUid != null || _loading) {
        setState(() {
          _loadedUid = null;
          _loading = false;
          _entries.clear();
          _myRank = null;
        });
      }
      return;
    }
    if (uid != _loadedUid) {
      _loadedUid = uid;
      _reload();
    }
  }

  /// Hidden UIDs never break the board: a failure just shows everyone.
  Future<Set<String>> _hiddenUids() async {
    final uid = ref.read(currentAuthAccountProvider)?.uid;
    if (uid == null) return const {};
    try {
      return await ref.read(friendsRepositoryProvider).hiddenUidSet();
    } catch (_) {
      return const {};
    }
  }

  Future<void> _reload() async {
    final uid = ref.read(currentAuthAccountProvider)?.uid;
    if (uid == null) return;
    final request = ++_request;
    setState(() {
      _loading = true;
      _failure = null;
      _entries.clear();
      _cursor = null;
      _myRank = null;
      _hasMore = false;
    });

    final repository = ref.read(leaderboardRepositoryProvider);
    try {
      // Blocks hide users in both directions (my blocks + who blocked me).
      _hidden = await _hiddenUids();
      final isBlocked = _hidden.contains;
      final page = await repository.fetchTop(
        scope: _scope,
        period: _period,
        rankBy: _rankBy,
        limit: _pageSize,
        isBlocked: isBlocked,
      );
      final rank = await repository.fetchMyRank(
        scope: _scope,
        period: _period,
        rankBy: _rankBy,
        isBlocked: isBlocked,
      );
      if (!mounted || request != _request) return;
      setState(() {
        _entries
          ..clear()
          ..addAll(page.entries);
        _cursor = page.nextCursor;
        _hasMore = page.nextCursor != null && _entries.length < _maxEntries;
        _myRank = rank;
        _loading = false;
      });
    } on LeaderboardException catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _failure = error.failure;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _loading || _loadingMore) return;
    final request = _request;
    setState(() => _loadingMore = true);
    try {
      final page = await ref
          .read(leaderboardRepositoryProvider)
          .fetchTop(
            scope: _scope,
            period: _period,
            rankBy: _rankBy,
            cursor: _cursor,
            limit: _pageSize,
            isBlocked: _hidden.contains,
          );
      if (!mounted || request != _request) return;
      final known = _entries.map((entry) => entry.uid).toSet();
      final remaining = _maxEntries - _entries.length;
      final additions = page.entries
          .where((entry) => !known.contains(entry.uid))
          .take(remaining < 0 ? 0 : remaining)
          .toList(growable: false);
      setState(() {
        _entries.addAll(additions);
        _cursor = page.nextCursor;
        _hasMore = page.nextCursor != null && _entries.length < _maxEntries;
        _loadingMore = false;
      });
    } on LeaderboardException catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _failure = error.failure;
        _loadingMore = false;
      });
    }
  }

  void _setScope(LeaderboardScope scope) {
    if (scope == _scope) return;
    setState(() => _scope = scope);
    _reload();
  }

  Future<void> _openFilter() async {
    final result = await showModalBottomSheet<_LeaderboardFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FilterSheet(period: _period, rankBy: _rankBy),
    );
    if (result == null || !mounted) return;
    if (result.period == _period && result.rankBy == _rankBy) return;
    setState(() {
      _period = result.period;
      _rankBy = result.rankBy;
    });
    _reload();
  }

  Future<void> _openProfile(LeaderboardEntry entry) async {
    await context.pushNamed(
      AppRouteNames.otherProfile,
      pathParameters: {'userId': entry.uid},
    );
    // A block or unfriend made on that profile changes who is visible.
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentAuthAccountProvider, (previous, next) {
      if (next?.uid != _loadedUid) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _ensureLoaded();
        });
      }
    });

    final account = ref.watch(currentAuthAccountProvider);
    if (account == null) {
      return _GuestLeaderboard(
        onSignIn: () => context.go(AppRoutePaths.welcome),
      );
    }
    return _buildBoard(context);
  }

  Widget _buildBoard(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: colors.screen,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.leaderboardTitle,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        color: colors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
              child: RSegmented(
                segments: [l10n.leaderboardFriends, l10n.leaderboardGlobal],
                selectedIndex: _scope.index,
                onChanged: (index) => _setScope(LeaderboardScope.values[index]),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: RChip(
                  label: l10n.leaderboardFilterButton(
                    _periodLabel(l10n, _period),
                    _rankLabel(l10n, _rankBy),
                  ),
                  icon: Icons.arrow_drop_down,
                  selected: true,
                  onSelected: (_) => _openFilter(),
                ),
              ),
            ),
            Expanded(child: _buildBody(context, l10n)),
            if (!_loading && _failure == null)
              _PinnedRank(
                rank: _myRank,
                rankBy: _rankBy,
                onTap: _myRank == null
                    ? null
                    : () => _openProfile(_myRank!.entry),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;

    if (_loading) {
      return Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 3, color: colors.teal),
        ),
      );
    }

    if (_failure != null) {
      return _MessageCard(
        icon: _failure == LeaderboardFailure.offline
            ? Icons.cloud_off
            : Icons.error_outline,
        title: l10n.leaderboardErrorTitle,
        body: _failure == LeaderboardFailure.offline
            ? l10n.leaderboardOffline
            : l10n.leaderboardErrorBody,
        action: RButton(
          label: l10n.leaderboardRetry,
          variant: RButtonVariant.secondary,
          expand: false,
          onPressed: _reload,
        ),
      );
    }

    if (_entries.isEmpty) {
      final friends = _scope == LeaderboardScope.friends;
      return _MessageCard(
        icon: Icons.emoji_events_outlined,
        title: friends
            ? l10n.leaderboardEmptyFriendsTitle
            : l10n.leaderboardEmptyGlobalTitle,
        body: friends
            ? l10n.leaderboardEmptyFriendsBody
            : l10n.leaderboardEmptyGlobalBody,
      );
    }

    final podium = _entries.length >= 3;
    final listStart = podium ? 3 : 0;
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth == 0 &&
            notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 240) {
          _loadMore();
        }
        return false;
      },
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 24),
        itemCount: (podium ? 1 : 0) + (_entries.length - listStart) + 1,
        itemBuilder: (context, index) {
          if (index == 0 && podium) {
            return _Podium(
              top: _entries.take(3).toList(growable: false),
              rankBy: _rankBy,
            );
          }
          final rowIndex = index - (podium ? 1 : 0);
          final entryIndex = listStart + rowIndex;
          if (entryIndex < _entries.length) {
            final entry = _entries[entryIndex];
            return _RankRow(
              rank: entryIndex + 1,
              entry: entry,
              rankBy: _rankBy,
              onTap: () => _openProfile(entry),
            );
          }
          return Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 14),
            child: Center(
              child: _loadingMore
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: colors.teal,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Filter sheet
// ---------------------------------------------------------------------------

class _LeaderboardFilter {
  const _LeaderboardFilter({required this.period, required this.rankBy});

  final LeaderboardPeriod period;
  final RankBy rankBy;
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.period, required this.rankBy});

  final LeaderboardPeriod period;
  final RankBy rankBy;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late LeaderboardPeriod _period = widget.period;
  late RankBy _rankBy = widget.rankBy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 20, 16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadiusDirectional.vertical(
            top: Radius.circular(26),
          ),
          border: BorderDirectional(
            top: BorderSide(color: colors.line, width: 2),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: colors.line,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.leaderboardFilterSheetTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: colors.ink,
                ),
              ),
              const SizedBox(height: 14),
              _SheetSectionLabel(label: l10n.leaderboardPeriodSection),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 2,
                children: [
                  for (final period in LeaderboardPeriod.values)
                    RChip(
                      label: _periodLabel(l10n, period),
                      selected: period == _period,
                      onSelected: (_) => setState(() => _period = period),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _SheetSectionLabel(label: l10n.leaderboardRankSection),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 2,
                children: [
                  for (final rankBy in RankBy.values)
                    RChip(
                      label: _rankLabel(l10n, rankBy),
                      selected: rankBy == _rankBy,
                      onSelected: (_) => setState(() => _rankBy = rankBy),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              RButton(
                label: l10n.leaderboardApply,
                onPressed: () => Navigator.of(context)
                    .pop(_LeaderboardFilter(period: _period, rankBy: _rankBy)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetSectionLabel extends StatelessWidget {
  const _SheetSectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.6,
        color: context.colors.muted,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Podium, rows, pinned rank
// ---------------------------------------------------------------------------

class _Podium extends StatelessWidget {
  const _Podium({required this.top, required this.rankBy});

  final List<LeaderboardEntry> top;
  final RankBy rankBy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 4, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: _PodiumColumn(entry: top[1], place: 2, rankBy: rankBy),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 112,
            child: _PodiumColumn(
              entry: top[0],
              place: 1,
              rankBy: rankBy,
              first: true,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _PodiumColumn(entry: top[2], place: 3, rankBy: rankBy),
          ),
        ],
      ),
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.entry,
    required this.place,
    required this.rankBy,
    this.first = false,
  });

  final LeaderboardEntry entry;
  final int place;
  final RankBy rankBy;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final medalColor = switch (place) {
      1 => colors.tierGold,
      2 => colors.tierSilver,
      _ => colors.tierBronze,
    };
    final value = _formatValue(l10n, rankBy, entry.valueFor(rankBy));

    return Semantics(
      label: '$place ${entry.username} $value',
      child: Container(
        padding: EdgeInsetsDirectional.fromSTEB(6, first ? 14 : 10, 6, 8),
        decoration: BoxDecoration(
          color: first ? colors.amberSoft : colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: BorderDirectional(
            top: BorderSide(
              color: first ? colors.amber : colors.line,
              width: 2,
            ),
            start: BorderSide(
              color: first ? colors.amber : colors.line,
              width: 2,
            ),
            end: BorderSide(
              color: first ? colors.amber : colors.line,
              width: 2,
            ),
            bottom: BorderSide(
              color: first ? colors.amber : colors.line,
              width: 4,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.workspace_premium, size: 14, color: medalColor),
                const SizedBox(width: 3),
                Text(
                  '$place',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: first ? colors.amberInk : colors.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            RAvatar(avatarId: entry.avatarId, size: first ? 40 : 34),
            const SizedBox(height: 4),
            Text(
              '@${entry.username}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: colors.ink,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: first ? colors.amberInk : colors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.rank,
    required this.entry,
    required this.rankBy,
    required this.onTap,
  });

  final int rank;
  final LeaderboardEntry entry;
  final RankBy rankBy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final value = _formatValue(l10n, rankBy, entry.valueFor(rankBy));

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 6),
      child: Semantics(
        button: true,
        label: '$rank ${entry.username} $value',
        child: RCard(
          margin: EdgeInsetsDirectional.zero,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    '$rank',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: colors.muted,
                    ),
                  ),
                ),
                RAvatar(avatarId: entry.avatarId, size: 26),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    '@${entry.username}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: colors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.muted,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(Icons.chevron_right, size: 16, color: colors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PinnedRank extends StatelessWidget {
  const _PinnedRank({required this.rank, required this.rankBy, this.onTap});

  final LeaderboardRank? rank;
  final RankBy rankBy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final entry = rank?.entry;
    final value = entry == null
        ? l10n.leaderboardUnranked
        : _formatValue(l10n, rankBy, entry.valueFor(rankBy));

    return Padding(
      // Clears the floating bottom navigation owned by AppShell.
      padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 88),
      child: Semantics(
        button: onTap != null,
        label: '${l10n.leaderboardYou(entry?.username ?? '')} $value',
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: RCard(
              variant: RCardVariant.tonal,
              margin: EdgeInsetsDirectional.zero,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              child: Row(
                children: [
                  Text(
                    rank == null ? '—' : l10n.leaderboardRankLabel(rank!.rank),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: colors.tealInk,
                    ),
                  ),
                  const SizedBox(width: 8),
                  RAvatar(avatarId: entry?.avatarId ?? 'owl', size: 26),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry == null
                          ? l10n.leaderboardUnranked
                          : l10n.leaderboardYou(entry.username),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: colors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: colors.tealInk,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Guest state (screen 22)
// ---------------------------------------------------------------------------

class _GuestLeaderboard extends StatelessWidget {
  const _GuestLeaderboard({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: colors.screen,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 110),
          children: [
            Text(
              l10n.leaderboardTitle,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
                color: colors.ink,
              ),
            ),
            const SizedBox(height: 12),
            ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 3.5, sigmaY: 3.5),
              child: const Opacity(
                opacity: 0.55,
                child: ExcludeSemantics(child: _PodiumPreview()),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -18),
              child: RCard(
                variant: RCardVariant.stacked,
                padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 16),
                child: Column(
                  children: [
                    Icon(Icons.emoji_events, size: 38, color: colors.amber),
                    const SizedBox(height: 6),
                    Text(
                      l10n.leaderboardSignInTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                        color: colors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.leaderboardSignInBody,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                        color: colors.muted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    RButton(
                      label: l10n.leaderboardSignInCta,
                      onPressed: onSignIn,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PodiumPreview extends StatelessWidget {
  const _PodiumPreview();

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: _PreviewColumn(place: 2, avatarId: 'fox')),
        SizedBox(width: 8),
        Expanded(
          flex: 112,
          child: _PreviewColumn(place: 1, avatarId: 'crown', first: true),
        ),
        SizedBox(width: 8),
        Expanded(child: _PreviewColumn(place: 3, avatarId: 'cat')),
      ],
    );
  }
}

class _PreviewColumn extends StatelessWidget {
  const _PreviewColumn({
    required this.place,
    required this.avatarId,
    this.first = false,
  });

  final int place;
  final String avatarId;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(6, first ? 14 : 10, 6, 8),
      decoration: BoxDecoration(
        color: first ? colors.amberSoft : colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: BorderDirectional(
          top: BorderSide(color: first ? colors.amber : colors.line, width: 2),
          start: BorderSide(
            color: first ? colors.amber : colors.line,
            width: 2,
          ),
          end: BorderSide(color: first ? colors.amber : colors.line, width: 2),
          bottom: BorderSide(
            color: first ? colors.amber : colors.line,
            width: 4,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$place',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: first ? colors.amberInk : colors.muted,
            ),
          ),
          const SizedBox(height: 4),
          RAvatar(avatarId: avatarId, size: first ? 40 : 34),
          const SizedBox(height: 6),
          Container(
            width: 42,
            height: 8,
            decoration: BoxDecoration(
              color: colors.line,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared helpers
// ---------------------------------------------------------------------------

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 20),
        child: RCard(
          variant: RCardVariant.stacked,
          padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 34, color: colors.muted),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: colors.ink,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                body,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                  color: colors.muted,
                ),
              ),
              if (action != null) ...[const SizedBox(height: 12), action!],
            ],
          ),
        ),
      ),
    );
  }
}

String _periodLabel(AppLocalizations l10n, LeaderboardPeriod period) {
  return switch (period) {
    LeaderboardPeriod.daily => l10n.leaderboardPeriodDaily,
    LeaderboardPeriod.weekly => l10n.leaderboardPeriodWeekly,
    LeaderboardPeriod.monthly => l10n.leaderboardPeriodMonthly,
    LeaderboardPeriod.allTime => l10n.leaderboardPeriodAllTime,
  };
}

String _rankLabel(AppLocalizations l10n, RankBy rankBy) {
  return switch (rankBy) {
    RankBy.xp => l10n.leaderboardRankXp,
    RankBy.cards => l10n.leaderboardRankCards,
    RankBy.streak => l10n.leaderboardRankStreak,
    RankBy.time => l10n.leaderboardRankTime,
  };
}

String _formatValue(AppLocalizations l10n, RankBy rankBy, int value) {
  final number = NumberFormat.decimalPattern(l10n.localeName);
  return switch (rankBy) {
    RankBy.xp => l10n.leaderboardValueXp(number.format(value)),
    RankBy.cards => l10n.leaderboardValueCards(number.format(value)),
    RankBy.streak => l10n.leaderboardValueStreak(value),
    RankBy.time => _formatTime(l10n, value),
  };
}

String _formatTime(AppLocalizations l10n, int seconds) {
  final duration = Duration(seconds: seconds);
  if (duration.inHours >= 1) {
    return l10n.leaderboardValueTimeHours(
      duration.inHours,
      duration.inMinutes.remainder(60),
    );
  }
  if (duration.inMinutes >= 1) {
    return l10n.leaderboardValueTimeMinutes(duration.inMinutes);
  }
  return l10n.leaderboardValueTimeSeconds(duration.inSeconds);
}
