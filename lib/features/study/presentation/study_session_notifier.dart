import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/core/di/providers.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/study/domain/study_repository.dart' as study;

class StudySessionState {
  StudySessionState({
    required List<Card> queue,
    this.index = 0,
    this.flipped = false,
    this.hintShown = false,
    this.answeredCount = 0,
    this.correctCount = 0,
    this.startedAt,
    this.canUndo = false,
    List<bool> answerCorrectness = const [],
  }) : queue = List.unmodifiable(queue),
       answerCorrectness = List.unmodifiable(answerCorrectness);

  final List<Card> queue;
  final int index;
  final bool flipped;
  final bool hintShown;
  final int answeredCount;
  final int correctCount;
  final DateTime? startedAt;
  final bool canUndo;
  final List<bool> answerCorrectness;

  Card? get currentCard => index < queue.length ? queue[index] : null;

  double get accuracy => answeredCount == 0 ? 0 : correctCount / answeredCount;

  StudySessionState copyWith({
    List<Card>? queue,
    int? index,
    bool? flipped,
    bool? hintShown,
    int? answeredCount,
    int? correctCount,
    DateTime? startedAt,
    bool? clearStartedAt,
    bool? canUndo,
    List<bool>? answerCorrectness,
  }) => StudySessionState(
    queue: queue ?? this.queue,
    index: index ?? this.index,
    flipped: flipped ?? this.flipped,
    hintShown: hintShown ?? this.hintShown,
    answeredCount: answeredCount ?? this.answeredCount,
    correctCount: correctCount ?? this.correctCount,
    startedAt: clearStartedAt == true ? null : startedAt ?? this.startedAt,
    canUndo: canUndo ?? this.canUndo,
    answerCorrectness: answerCorrectness ?? this.answerCorrectness,
  );

  factory StudySessionState.empty() => StudySessionState(queue: const []);
}

class StudySessionNotifier extends Notifier<StudySessionState> {
  late StreamController<study.AnswerEvent> _answerEvents;
  final List<String> _reviewLogIds = [];

  Stream<study.AnswerEvent> get onAnswered => _answerEvents.stream;

  @override
  StudySessionState build() {
    _answerEvents = StreamController<study.AnswerEvent>.broadcast();
    ref.onDispose(_answerEvents.close);
    return StudySessionState.empty();
  }

  Future<void> start({String? deckId, bool allDue = false}) async {
    final queue = await ref.read(buildStudyQueueProvider)(
      deckId: deckId,
      allDue: allDue,
    );
    _reviewLogIds.clear();
    state = StudySessionState(queue: queue, startedAt: DateTime.now());
  }

  void flip() {
    if (state.currentCard == null) return;
    state = state.copyWith(flipped: !state.flipped);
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
    final event = await ref.read(answerCardProvider)(
      cardId: card.id,
      rating: rating,
      now: DateTime.now(),
    );
    if (event == null) return;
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
    _answerEvents.add(event);
  }

  Future<void> undo() async {
    if (!state.canUndo || _reviewLogIds.isEmpty) return;
    final restored = await ref.read(undoLastAnswerProvider)(_reviewLogIds.last);
    if (restored == null) return;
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
  }
}

final studySessionNotifierProvider =
    NotifierProvider<StudySessionNotifier, StudySessionState>(
      StudySessionNotifier.new,
    );
