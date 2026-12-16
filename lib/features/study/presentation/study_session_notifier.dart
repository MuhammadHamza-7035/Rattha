import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/di/providers.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/gamification/domain/gamification_repository.dart';
import 'package:rattha/features/gamification/domain/streak.dart';
import 'package:rattha/features/gamification/domain/xp.dart';
import 'package:rattha/features/gamification/gamification_providers.dart';
import 'package:rattha/features/leaderboard/domain/leaderboard_models.dart';
import 'package:rattha/features/leaderboard/leaderboard_providers.dart';
import 'package:rattha/features/settings/domain/settings_repository.dart';
import 'package:rattha/features/settings/settings_providers.dart';
import 'package:rattha/features/study/domain/scheduler.dart';
import 'package:rattha/features/study/domain/session_rewards.dart';
import 'package:rattha/features/study/domain/study_repository.dart' as study;

class StudySessionState {
  StudySessionState({
    required List<Card> queue,
    this.deckId,
    this.deckName,
    this.tag,
    this.index = 0,
    this.flipped = false,
    this.hintShown = false,
    this.answeredCount = 0,
    this.correctCount = 0,
    this.startedAt,
    this.canUndo = false,
    this.note,
    this.preview,
    this.rewards = SessionRewards.empty,
    List<bool> answerCorrectness = const [],
  }) : queue = List.unmodifiable(queue),
       answerCorrectness = List.unmodifiable(answerCorrectness);

  final List<Card> queue;
  final String? deckId;
  final String? deckName;
  final String? tag;
  final int index;
  final bool flipped;
  final bool hintShown;
  final int answeredCount;
  final int correctCount;
  final DateTime? startedAt;
  final bool canUndo;
  final Note? note;
  final SchedulePreview? preview;
  final SessionRewards rewards;
  final List<bool> answerCorrectness;

  Card? get currentCard => index < queue.length ? queue[index] : null;

  /// One-based position shown in the top bar; stays at `total` after the last
  /// answer so the summary transition never renders `43 / 42`.
  int get position {
    if (queue.isEmpty) return 0;
    return index >= queue.length ? queue.length : index + 1;
  }

  double get progress {
    if (queue.isEmpty) return 0;
    return (answeredCount / queue.length).clamp(0.0, 1.0);
  }

  double get accuracy => answeredCount == 0 ? 0 : correctCount / answeredCount;

  StudySessionState copyWith({
    List<Card>? queue,
    String? deckId,
    String? deckName,
    String? tag,
    int? index,
    bool? flipped,
    bool? hintShown,
    int? answeredCount,
    int? correctCount,
    DateTime? startedAt,
    bool? clearStartedAt,
    bool? canUndo,
    Object? note = _notSet,
    Object? preview = _notSet,
    SessionRewards? rewards,
    List<bool>? answerCorrectness,
  }) => StudySessionState(
    queue: queue ?? this.queue,
    deckId: deckId ?? this.deckId,
    deckName: deckName ?? this.deckName,
    tag: tag ?? this.tag,
    index: index ?? this.index,
    flipped: flipped ?? this.flipped,
    hintShown: hintShown ?? this.hintShown,
    answeredCount: answeredCount ?? this.answeredCount,
    correctCount: correctCount ?? this.correctCount,
    startedAt: clearStartedAt == true ? null : startedAt ?? this.startedAt,
    canUndo: canUndo ?? this.canUndo,
    note: identical(note, _notSet) ? this.note : note as Note?,
    preview: identical(preview, _notSet)
        ? this.preview
        : preview as SchedulePreview?,
    rewards: rewards ?? this.rewards,
    answerCorrectness: answerCorrectness ?? this.answerCorrectness,
  );

  factory StudySessionState.empty() => StudySessionState(queue: const []);
}

const _notSet = Object();

class StudySessionNotifier extends Notifier<StudySessionState> {
  late StreamController<study.AnswerEvent> _answerEvents;
  final List<String> _reviewLogIds = [];
  final List<StreakEvent> _streakEvents = [];
  GamificationSnapshot? _sessionStart;
  bool _finalized = false;
  SessionRewards _lastRewards = SessionRewards.empty;

  Stream<study.AnswerEvent> get onAnswered => _answerEvents.stream;

  SessionRewards get lastRewards => _lastRewards;

  @override
  StudySessionState build() {
    _answerEvents = StreamController<study.AnswerEvent>.broadcast();
    ref.onDispose(_answerEvents.close);
    _reviewLogIds.clear();
    _streakEvents.clear();
    _sessionStart = null;
    _finalized = false;
    _lastRewards = SessionRewards.empty;
    return StudySessionState.empty();
  }

  Future<void> start({
    String? deckId,
    String? tag,
    bool allDue = false,
    bool ignoreDue = false,
    bool quick = false,
  }) async {
    final queue = quick
        ? await ref.read(buildQuickQueueProvider)()
        : await ref.read(buildStudyQueueProvider)(
            deckId: deckId,
            tag: tag,
            allDue: allDue,
            ignoreDue: ignoreDue,
          );
    final deckName = tag == null
        ? await _resolveDeckName(deckId, allDue: allDue || quick)
        : null;
    _reviewLogIds.clear();
    _streakEvents.clear();
    _sessionStart = null;
    _finalized = false;
    _lastRewards = SessionRewards.empty;
    if (queue.isNotEmpty) {
      final start = await ref
          .read(gamificationEngineProvider)
          .beginSession(DateTime.now());
      _sessionStart = start.snapshot;
      _streakEvents.addAll(start.streakEvents);
    }
    state = StudySessionState(
      queue: queue,
      deckId: deckId,
      deckName: deckName,
      tag: tag,
      startedAt: DateTime.now(),
    );
    await _hydrateCurrent();
  }

  void flip() {
    if (state.currentCard == null) return;
    state = state.copyWith(flipped: !state.flipped);
  }

  void toggleHint() {
    if (state.currentCard == null) return;
    state = state.copyWith(hintShown: !state.hintShown);
  }

  void showHint() {
    if (state.currentCard == null) return;
    state = state.copyWith(hintShown: true);
  }

  Future<void> rate(study.Rating rating) async {
    final card = state.currentCard;
    if (card == null || !state.flipped) {
      return;
    }
    final repository = ref.read(settingsRepositoryProvider);
    final learningSteps = repository is SettingsPreferencesRepository
        ? (await (repository as SettingsPreferencesRepository).readSnapshot())
              .learningSteps
        : const [Duration(minutes: 1), Duration(minutes: 10)];
    final event = await ref.read(answerCardProvider)(
      cardId: card.id,
      rating: rating,
      now: DateTime.now(),
      learningSteps: learningSteps,
    );
    if (event == null) return;
    final recorded = await ref
        .read(gamificationEngineProvider)
        .recordAnswer(
          reviewLogId: event.reviewLogId,
          rating: _xpRating(rating),
          firstViewOfNewCard: card.state == 'new',
          at: event.reviewedAt,
        );
    _streakEvents.addAll(recorded.streakEvents);
    ref.read(gamificationRevisionProvider.notifier).bump();
    _reviewLogIds.add(event.reviewLogId);
    final correct = rating == study.Rating.good || rating == study.Rating.easy;
    final correctness = [...state.answerCorrectness, correct];
    state = state.copyWith(
      queue: [
        ...state.queue.take(state.index),
        event.card,
        ...state.queue.skip(state.index + 1),
      ],
      index: state.index + 1,
      flipped: false,
      hintShown: false,
      answeredCount: correctness.length,
      correctCount: correctness.where((answer) => answer).length,
      canUndo: true,
      answerCorrectness: correctness,
    );
    await _hydrateCurrent();
    _answerEvents.add(event);
  }

  Future<void> undo() async {
    if (!state.canUndo || _reviewLogIds.isEmpty) return;
    final restored = await ref.read(undoLastAnswerProvider)(_reviewLogIds.last);
    if (restored == null) return;
    ref.read(gamificationRevisionProvider.notifier).bump();
    _reviewLogIds.removeLast();
    final answerIndex = state.index - 1;
    final correctness = [...state.answerCorrectness]..removeLast();
    final queue = [...state.queue];
    if (answerIndex >= 0 && answerIndex < queue.length) {
      queue[answerIndex] = restored;
    }
    state = state.copyWith(
      queue: queue,
      index: answerIndex < 0 ? 0 : answerIndex,
      flipped: false,
      hintShown: false,
      answeredCount: correctness.length,
      correctCount: correctness.where((answer) => answer).length,
      canUndo: _reviewLogIds.isNotEmpty,
      answerCorrectness: correctness,
    );
    await _hydrateCurrent();
  }

  /// Adds session/goal bonuses and evaluates badges once the queue is done.
  Future<SessionRewards> finishSession() async {
    if (_finalized) return _lastRewards;
    final start = _sessionStart;
    final now = DateTime.now();
    if (start == null) {
      _finalized = true;
      _lastRewards = SessionRewards.empty;
      return _lastRewards;
    }

    final result = await ref
        .read(gamificationEngineProvider)
        .finishSession(
          start: start,
          answeredCount: state.answeredCount,
          startedAt: state.startedAt ?? now,
          at: now,
        );

    var freezeUsed = false;
    int? streakLostFrom;
    for (final event in _streakEvents) {
      if (event is FreezeUsed) freezeUsed = true;
      if (event is StreakLost) streakLostFrom = event.previousDays;
    }

    final leveledUp = result.levelTo > result.levelFrom;
    _lastRewards = SessionRewards(
      xp: result.xpEarned,
      streakDays: result.streakDays,
      levelFrom: leveledUp ? result.levelFrom : null,
      levelTo: leveledUp ? result.levelTo : null,
      newBadges: [
        for (final award in result.newBadges)
          SessionBadgeReward(
            familyId: award.family.name,
            tierId: award.tier.name,
          ),
      ],
      freezeUsed: freezeUsed,
      streakLostFrom: streakLostFrom,
      goalHit: result.goalHit,
    );
    _finalized = true;
    state = state.copyWith(rewards: _lastRewards);
    ref.read(gamificationRevisionProvider.notifier).bump();

    // Best-effort: guests no-op, offline writes queue in Firestore persistence.
    unawaited(
      _publishLeaderboardProgress(
        xp: result.xpEarned,
        cards: state.answeredCount,
        startedAt: state.startedAt,
        finishedAt: now,
        streak: result.streakDays,
      ),
    );

    final settingsRepository = ref.read(settingsRepositoryProvider);
    if (settingsRepository is SettingsPreferencesRepository) {
      final settings =
          await (settingsRepository as SettingsPreferencesRepository)
              .readSnapshot();
      if (settings.remindersEnabled) {
        await ref.read(reminderServiceProvider).reschedule(settings);
      }
    }
    return _lastRewards;
  }

  /// Publishes this session's XP/cards/time to the online boards.
  ///
  /// Fire-and-forget: guests no-op and offline writes are queued by Firestore.
  Future<void> _publishLeaderboardProgress({
    required int xp,
    required int cards,
    required DateTime? startedAt,
    required DateTime finishedAt,
    required int streak,
  }) async {
    try {
      final elapsed = startedAt == null
          ? 0
          : finishedAt.difference(startedAt).inSeconds;
      await ref
          .read(leaderboardRepositoryProvider)
          .publishProgress(
            LeaderboardProgressDelta(
              xp: xp,
              cards: cards,
              timeSecs: elapsed < 0 ? 0 : elapsed,
              streak: streak,
            ),
            at: finishedAt,
          );
    } on LeaderboardException {
      // The session is already saved locally; the next session republishes.
    } catch (_) {
      // Never let a remote failure break the summary flow.
    }
  }

  Future<void> suspendCurrent() async {
    final card = state.currentCard;
    if (card == null) return;
    await ref.read(suspendCardProvider)(card.id);
    state = state.copyWith(
      index: state.index + 1,
      flipped: false,
      hintShown: false,
    );
    await _hydrateCurrent();
  }

  /// Re-reads the current note after the editor changes it.
  Future<void> refreshCurrent() => _hydrateCurrent();

  Future<String?> _resolveDeckName(
    String? deckId, {
    required bool allDue,
  }) async {
    if (allDue || deckId == null) return null;
    final nodes = await ref.read(deckRepositoryProvider).watchTree().first;
    return _findDeckName(nodes, deckId);
  }

  String? _findDeckName(List<DeckTreeNode> nodes, String deckId) {
    for (final node in nodes) {
      if (node.deck.id == deckId) return node.deck.name;
      final nested = _findDeckName(node.children, deckId);
      if (nested != null) return nested;
    }
    return null;
  }

  XpRating _xpRating(study.Rating rating) => switch (rating) {
    study.Rating.again => XpRating.again,
    study.Rating.hard => XpRating.hard,
    study.Rating.good => XpRating.good,
    study.Rating.easy => XpRating.easy,
  };

  Future<void> _hydrateCurrent() async {
    final card = state.currentCard;
    if (card == null) {
      state = state.copyWith(note: null, preview: null);
      return;
    }

    final entry = await ref.read(cardRepositoryProvider).findCard(card.id);
    final cardWithSettings = await ref
        .read(studyRepositoryProvider)
        .getCardWithSettings(card.id);
    final repository = ref.read(settingsRepositoryProvider);
    final learningSteps = repository is SettingsPreferencesRepository
        ? (await (repository as SettingsPreferencesRepository).readSnapshot())
              .learningSteps
        : const [Duration(minutes: 1), Duration(minutes: 10)];
    final preview = cardWithSettings == null
        ? null
        : ref
              .read(studySchedulerProvider)
              .preview(
                cardWithSettings.card,
                DateTime.now(),
                ScheduleParams(
                  desiredRetention:
                      cardWithSettings.settings.targetRetention ?? 0.9,
                  learningSteps: learningSteps,
                ),
              );

    if (state.currentCard?.id != card.id) return;
    state = state.copyWith(note: entry?.note, preview: preview);
  }
}

final studySessionNotifierProvider =
    NotifierProvider<StudySessionNotifier, StudySessionState>(
      StudySessionNotifier.new,
    );
