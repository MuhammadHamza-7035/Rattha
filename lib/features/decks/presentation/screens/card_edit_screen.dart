import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_chip.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/decks/presentation/card_edit_notifier.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 16 — edit, suspend, or delete one card.
class CardEditScreen extends ConsumerWidget {
  const CardEditScreen({super.key, required this.cardId});

  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(cardEditProvider(cardId));

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 14),
          child: async.when(
            loading: () => const SizedBox.shrink(),
            error: (error, stackTrace) => Column(
              children: [
                RTopBar(
                  title: l10n.cardEditTitle,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      l10n.cardNotFound,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: context.colors.muted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            data: (state) => _CardEditForm(cardId: cardId, state: state),
          ),
        ),
      ),
    );
  }
}

class _CardEditForm extends ConsumerStatefulWidget {
  const _CardEditForm({required this.cardId, required this.state});

  final String cardId;
  final CardEditState state;

  @override
  ConsumerState<_CardEditForm> createState() => _CardEditFormState();
}

class _CardEditFormState extends ConsumerState<_CardEditForm> {
  late final TextEditingController _question = TextEditingController(
    text: widget.state.note.question,
  );
  late final TextEditingController _answer = TextEditingController(
    text: widget.state.note.answer,
  );
  late final TextEditingController _hint = TextEditingController(
    text: widget.state.note.hint ?? '',
  );
  late final TextEditingController _source = TextEditingController(
    text: widget.state.note.source ?? '',
  );
  late final TextEditingController _tags = TextEditingController(
    text: widget.state.note.tags.join(', '),
  );

  String? _questionError;
  String? _answerError;

  @override
  void dispose() {
    _question.dispose();
    _answer.dispose();
    _hint.dispose();
    _source.dispose();
    _tags.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final question = _question.text.trim();
    final answer = _answer.text.trim();
    setState(() {
      _questionError = question.isEmpty ? l10n.cardQuestionRequired : null;
      _answerError = answer.isEmpty ? l10n.cardAnswerRequired : null;
    });
    if (question.isEmpty || answer.isEmpty) return;

    await ref
        .read(cardEditProvider(widget.cardId).notifier)
        .save(
          question: question,
          answer: answer,
          hint: _hint.text,
          source: _source.text,
          tags: _tags.text
              .split(',')
              .map((tag) => tag.trim())
              .where((tag) => tag.isNotEmpty)
              .toList(growable: false),
        );
    if (!mounted) return;
    Navigator.of(context).maybePop();
  }

  Future<void> _toggleSuspended() async {
    await ref.read(cardEditProvider(widget.cardId).notifier).toggleSuspended();
  }

  Future<void> _delete() async {
    await ref.read(cardEditProvider(widget.cardId).notifier).deleteNote();
    if (!mounted) return;
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final note = widget.state.note;

    return Column(
      children: [
        RTopBar(
          title: l10n.cardEditTitle,
          onBack: () => Navigator.of(context).maybePop(),
          actions: [
            RChip(
              label: l10n.cardEditSave,
              selected: true,
              onSelected: (_) => _save(),
            ),
          ],
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.only(bottom: 12),
            children: [
              if (note.reversed)
                RCard(
                  variant: RCardVariant.tonal,
                  margin: const EdgeInsetsDirectional.only(bottom: 12),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${l10n.cardEditReversedLabel} ',
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        TextSpan(text: l10n.cardEditReversedInfo),
                      ],
                    ),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                      color: colors.tealInk,
                    ),
                  ),
                ),
              RCard(
                margin: const EdgeInsetsDirectional.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RTextField(
                      label: l10n.cardEditQuestionLabel,
                      controller: _question,
                      errorText: _questionError,
                      maxLines: 3,
                      onChanged: (_) {
                        if (_questionError != null) {
                          setState(() => _questionError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    RTextField(
                      label: l10n.cardEditAnswerLabel,
                      controller: _answer,
                      errorText: _answerError,
                      minLines: 3,
                      maxLines: 8,
                      onChanged: (_) {
                        if (_answerError != null) {
                          setState(() => _answerError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    RTextField(
                      label: l10n.cardEditHintLabel,
                      controller: _hint,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    RTextField(
                      label: l10n.cardEditSourceLabel,
                      controller: _source,
                    ),
                    const SizedBox(height: 12),
                    RTextField(
                      label: l10n.cardEditTagsLabel,
                      helperText: l10n.importTagsHelper,
                      controller: _tags,
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: RButton(
                      label: widget.state.isSuspended
                          ? l10n.cardUnsuspend
                          : l10n.cardSuspend,
                      icon: widget.state.isSuspended
                          ? Icons.play_arrow
                          : Icons.pause,
                      variant: RButtonVariant.secondary,
                      onPressed: _toggleSuspended,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RButton(
                      label: l10n.cardDelete,
                      icon: Icons.delete_outline,
                      variant: RButtonVariant.danger,
                      onPressed: _delete,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
