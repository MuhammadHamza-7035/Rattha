import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/di/providers.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/utils/duration_label.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_modal.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/core/widgets/r_progress_bar.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/core/widgets/rating_button.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/settings/domain/settings_repository.dart';
import 'package:rattha/features/study/domain/study_repository.dart' as study;
import 'package:rattha/features/study/presentation/study_session_notifier.dart';
import 'package:rattha/features/study/presentation/widgets/answer_markdown.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 18 — focused study session with flip, hint and FSRS ratings.
///
/// The card area stays scrollable so long Markdown answers never overflow.
class StudyScreen extends ConsumerStatefulWidget {
  const StudyScreen({
    super.key,
    this.deckId,
    this.tag,
    this.anyway = false,
    this.quick = false,
  });

  /// Deck id to study, or `null` for every deck.
  final String? deckId;

  /// Studies due cards carrying this tag across all decks.
  final String? tag;

  /// Studies cards even when they are not due yet ("Study anyway").
  final bool anyway;

  /// Uses the "Quick 5" mini-session queue across all decks.
  final bool quick;

  @override
  ConsumerState<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends ConsumerState<StudyScreen> {
  final ScrollController _scrollController = ScrollController();
  static const _textScales = [1.0, 1.15, 1.3];

  bool _starting = true;
  int _textSizeIndex = 0;

  double get _textScale => _textScales[_textSizeIndex];

  @override
  void initState() {
    super.initState();
    _loadTextSize();
    _start();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadTextSize() async {
    final index = await ref
        .read(settingsRepositoryProvider)
        .cardTextSizeIndex();
    if (!mounted) return;
    setState(() => _textSizeIndex = index.clamp(0, _textScales.length - 1));
  }

  Future<void> _start() async {
    await ref
        .read(studySessionNotifierProvider.notifier)
        .start(
          deckId: widget.deckId,
          tag: widget.tag,
          allDue: widget.deckId == null || widget.tag != null,
          ignoreDue: widget.anyway,
          quick: widget.quick,
        );
    if (!mounted) return;
    final state = ref.read(studySessionNotifierProvider);
    if (state.currentCard == null) {
      context.pushReplacementNamed(
        AppRouteNames.nothingDue,
        queryParameters: {
          'deck': widget.deckId ?? 'all',
          if (widget.tag != null) 'tag': widget.tag!,
        },
      );
      return;
    }
    setState(() => _starting = false);
  }

  Future<void> _rate(study.Rating rating) async {
    final repository = ref.read(settingsRepositoryProvider);
    final snapshot = repository is SettingsPreferencesRepository
        ? await (repository as SettingsPreferencesRepository).readSnapshot()
        : null;
    final haptics =
        snapshot?.hapticsEnabled ?? await repository.isHapticsEnabled();
    if (haptics) {
      await HapticFeedback.mediumImpact();
    }
    if (snapshot?.soundEnabled ?? false) {
      await SystemSound.play(SystemSoundType.click);
    }
    await ref.read(studySessionNotifierProvider.notifier).rate(rating);
    if (!mounted) return;
    await _finishIfDone();
  }

  Future<void> _undo() async {
    await ref.read(studySessionNotifierProvider.notifier).undo();
  }

  Future<void> _suspend() async {
    await ref.read(studySessionNotifierProvider.notifier).suspendCurrent();
    if (!mounted) return;
    await _finishIfDone();
  }

  Future<void> _cycleTextSize() async {
    final next = (_textSizeIndex + 1) % _textScales.length;
    setState(() => _textSizeIndex = next);
    await ref.read(settingsRepositoryProvider).setCardTextSizeIndex(next);
  }

  Future<void> _editCard(String cardId) async {
    await context.pushNamed(
      AppRouteNames.cardDetail,
      pathParameters: {'id': cardId},
    );
    if (!mounted) return;
    await ref.read(studySessionNotifierProvider.notifier).refreshCurrent();
  }

  Future<void> _finishIfDone() async {
    final state = ref.read(studySessionNotifierProvider);
    if (state.queue.isEmpty || state.currentCard != null) return;
    final rewards = await ref
        .read(studySessionNotifierProvider.notifier)
        .finishSession();
    if (!mounted) return;
    context.pushReplacementNamed(
      AppRouteNames.studySummary,
      queryParameters: {'goalHit': '${rewards.goalHit}'},
      extra: rewards,
    );
  }

  Future<void> _close() async {
    final l10n = AppLocalizations.of(context);
    final state = ref.read(studySessionNotifierProvider);
    if (state.answeredCount == 0) {
      _exit();
      return;
    }
    final end = await showRDialog<bool>(
      context: context,
      child: RDialog(
        title: l10n.studyExitTitle,
        message: l10n.studyExitBody,
        actions: [
          RButton(
            label: l10n.studyKeepStudying,
            variant: RButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          RButton(
            label: l10n.studyEndSession,
            variant: RButtonVariant.danger,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (end == true && mounted) _exit();
  }

  void _exit() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutePaths.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(studySessionNotifierProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              state: state,
              onClose: _close,
              onUndo: state.canUndo ? _undo : null,
              onMenu: _onMenu,
            ),
            Expanded(
              child: _starting
                  ? const Center(child: CircularProgressIndicator())
                  : state.currentCard == null || state.note == null
                  ? Center(
                      child: Text(
                        l10n.studyNoCards,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: context.colors.muted,
                        ),
                      ),
                    )
                  : _buildCardBody(context, state, l10n),
            ),
            if (!_starting && state.currentCard != null && state.note != null)
              _buildActionBar(context, state, l10n),
          ],
        ),
      ),
    );
  }

  void _onMenu(String value) {
    switch (value) {
      case 'text':
        _cycleTextSize();
      case 'suspend':
        _suspend();
      case 'edit':
        final card = ref.read(studySessionNotifierProvider).currentCard;
        if (card != null) _editCard(card.id);
    }
  }

  Widget _buildCardBody(
    BuildContext context,
    StudySessionState state,
    AppLocalizations l10n,
  ) {
    final note = state.note!;
    final reduceMotion = context.reduceMotion;

    return SingleChildScrollView(
      key: const Key('study-card-scroll'),
      controller: _scrollController,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 12),
      child: AnimatedSwitcher(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 200),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          if (reduceMotion) return child;
          final turn = Tween<double>(
            begin: 0.55,
            end: 0,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));
          return AnimatedBuilder(
            animation: turn,
            builder: (context, _) => Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(turn.value),
              child: Opacity(
                opacity: (1 - turn.value * 0.5).clamp(0.0, 1.0),
                child: child,
              ),
            ),
          );
        },
        child: state.flipped
            ? _AnswerFace(
                key: ValueKey('back-${state.currentCard?.id}'),
                note: note,
                scale: _textScale,
                onFlip: () =>
                    ref.read(studySessionNotifierProvider.notifier).flip(),
                l10n: l10n,
              )
            : _QuestionFace(
                key: ValueKey('front-${state.currentCard?.id}'),
                note: note,
                scale: _textScale,
                hintShown: state.hintShown,
                onFlip: () =>
                    ref.read(studySessionNotifierProvider.notifier).flip(),
                onToggleHint: () => ref
                    .read(studySessionNotifierProvider.notifier)
                    .toggleHint(),
                l10n: l10n,
              ),
      ),
    );
  }

  Widget _buildActionBar(
    BuildContext context,
    StudySessionState state,
    AppLocalizations l10n,
  ) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 12),
      child: state.flipped
          ? Row(
              children: [
                _ratingButton(
                  state,
                  context,
                  rating: Rating.again,
                  domain: study.Rating.again,
                  label: l10n.ratingAgain,
                ),
                const SizedBox(width: 6),
                _ratingButton(
                  state,
                  context,
                  rating: Rating.hard,
                  domain: study.Rating.hard,
                  label: l10n.ratingHard,
                ),
                const SizedBox(width: 6),
                _ratingButton(
                  state,
                  context,
                  rating: Rating.good,
                  domain: study.Rating.good,
                  label: l10n.ratingGood,
                ),
                const SizedBox(width: 6),
                _ratingButton(
                  state,
                  context,
                  rating: Rating.easy,
                  domain: study.Rating.easy,
                  label: l10n.ratingEasy,
                ),
              ],
            )
          : RButton(
              label: l10n.studyShowAnswer,
              icon: Icons.visibility_outlined,
              onPressed: () =>
                  ref.read(studySessionNotifierProvider.notifier).flip(),
            ),
    );
  }

  Widget _ratingButton(
    StudySessionState state,
    BuildContext context, {
    required Rating rating,
    required study.Rating domain,
    required String label,
  }) {
    final duration = state.preview?[domain];
    return Expanded(
      child: RatingButton(
        rating: rating,
        label: label,
        timeLabel: duration == null ? null : durationLabel(duration),
        onPressed: () => _rate(domain),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.state,
    required this.onClose,
    required this.onUndo,
    required this.onMenu,
  });

  final StudySessionState state;
  final VoidCallback onClose;
  final VoidCallback? onUndo;
  final ValueChanged<String> onMenu;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final title =
        state.deckName ??
        (state.tag == null
            ? l10n.studyAllDecks
            : l10n.studyTagTitle(state.tag!));

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 4),
      child: Row(
        children: [
          RIconButton(
            icon: Icons.close,
            semanticLabel: l10n.studyExitTooltip,
            onPressed: onClose,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: colors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.studyCount(state.position, state.queue.length),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                RProgressBar(value: state.progress),
              ],
            ),
          ),
          const SizedBox(width: 8),
          RIconButton(
            icon: Icons.undo,
            semanticLabel: l10n.studyUndoTooltip,
            onPressed: onUndo,
          ),
          PopupMenuButton<String>(
            tooltip: l10n.studyToolsTooltip,
            icon: Icon(Icons.more_horiz, color: colors.ink),
            onSelected: onMenu,
            itemBuilder: (context) => [
              PopupMenuItem(value: 'text', child: Text(l10n.studyMenuTextSize)),
              PopupMenuItem(
                value: 'suspend',
                child: Text(l10n.studyMenuSuspend),
              ),
              PopupMenuItem(value: 'edit', child: Text(l10n.studyMenuEditCard)),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuestionFace extends StatelessWidget {
  const _QuestionFace({
    super.key,
    required this.note,
    required this.scale,
    required this.hintShown,
    required this.onFlip,
    required this.onToggleHint,
    required this.l10n,
  });

  final Note note;
  final double scale;
  final bool hintShown;
  final VoidCallback onFlip;
  final VoidCallback onToggleHint;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tags = note.tags;
    final hint = note.hint;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onFlip,
      child: RCard(
        variant: RCardVariant.stacked,
        margin: EdgeInsetsDirectional.zero,
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                RPill(label: l10n.studyFrontPill, kind: RPillKind.due),
                if (tags.isNotEmpty)
                  RPill(label: tags.take(3).join(' · '), kind: RPillKind.muted),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              note.question,
              style: TextStyle(
                fontSize: 18 * scale,
                fontWeight: FontWeight.w900,
                height: 1.4,
                color: colors.ink,
              ),
            ),
            if (hintShown && hint != null && hint.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              RCard(
                variant: RCardVariant.amber,
                margin: EdgeInsetsDirectional.zero,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${l10n.studyHintPrefix} ',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      TextSpan(text: hint),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 12 * scale,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                    color: colors.amberInk,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsetsDirectional.only(top: 10),
              decoration: BoxDecoration(
                border: BorderDirectional(
                  top: BorderSide(color: colors.line, width: 1),
                ),
              ),
              child: Row(
                children: [
                  RButton(
                    label: hintShown ? l10n.studyHideHint : l10n.studyHintLabel,
                    icon: Icons.lightbulb_outline,
                    variant: RButtonVariant.tonal,
                    expand: false,
                    onPressed: onToggleHint,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.studyHintPrompt,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.muted,
                      ),
                    ),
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

class _AnswerFace extends StatelessWidget {
  const _AnswerFace({
    super.key,
    required this.note,
    required this.scale,
    required this.onFlip,
    required this.l10n,
  });

  final Note note;
  final double scale;
  final VoidCallback onFlip;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final source = note.source;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onFlip,
      child: RCard(
        variant: RCardVariant.stacked,
        margin: EdgeInsetsDirectional.zero,
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                RPill(label: l10n.studyAnswerPill, kind: RPillKind.amber),
                const Spacer(),
                RButton(
                  label: l10n.studyFrontSide,
                  icon: Icons.refresh,
                  variant: RButtonVariant.text,
                  expand: false,
                  onPressed: onFlip,
                ),
              ],
            ),
            const SizedBox(height: 10),
            AnswerMarkdown(data: note.answer, scale: scale),
            if (source != null && source.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                l10n.studySource(source),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.muted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
