import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/importer/domain/markdown_card_parser.dart';
import 'package:rattha/features/importer/presentation/import_session_notifier.dart';
import 'package:rattha/features/importer/presentation/widgets/import_preview_widgets.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Route payload for screen 11.
class ImportFixTarget {
  const ImportFixTarget({required this.card, required this.number});

  final ParsedCard card;
  final int number;
}

/// Screen 11 — edit a flagged card before it is imported.
class ImportFixCardScreen extends ConsumerStatefulWidget {
  const ImportFixCardScreen({super.key, this.target});

  final ImportFixTarget? target;

  @override
  ConsumerState<ImportFixCardScreen> createState() =>
      _ImportFixCardScreenState();
}

class _ImportFixCardScreenState extends ConsumerState<ImportFixCardScreen> {
  late final ParsedCard? _card = widget.target?.card;
  late final TextEditingController _question = TextEditingController(
    text: _card?.question ?? '',
  );
  late final TextEditingController _answer = TextEditingController(
    text: _card?.answer ?? '',
  );
  late final TextEditingController _hint = TextEditingController(
    text: _card?.hint ?? '',
  );
  late final TextEditingController _source = TextEditingController(
    text: _card?.source ?? '',
  );
  late final TextEditingController _tags = TextEditingController(
    text: _card?.tags.join(', ') ?? '',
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

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutePaths.importPreview);
    }
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final card = _card;
    final question = _question.text.trim();
    final answer = _answer.text.trim();
    setState(() {
      _questionError = question.isEmpty ? l10n.importQuestionRequired : null;
      _answerError = answer.isEmpty ? l10n.importAnswerRequired : null;
    });
    if (card == null || question.isEmpty || answer.isEmpty) return;

    final hint = _hint.text.trim();
    final source = _source.text.trim();
    ref
        .read(importSessionNotifierProvider.notifier)
        .fixCard(
          card,
          question: question,
          answer: answer,
          hint: hint.isEmpty ? null : hint,
          source: source.isEmpty ? null : source,
          tags: _tags.text
              .split(',')
              .map((tag) => tag.trim())
              .where((tag) => tag.isNotEmpty)
              .toList(growable: false),
        );
    _back();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final card = _card;
    final target = widget.target;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 14),
          child: Column(
            children: [
              RTopBar(
                title: target == null
                    ? l10n.importPreviewTitle
                    : l10n.importFixCardTitle(target.number),
                onBack: _back,
              ),
              Expanded(
                child: card == null
                    ? Center(
                        child: Text(
                          l10n.importCardNotFound,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: colors.muted,
                          ),
                        ),
                      )
                    : ListView(
                        children: [
                          RCard(
                            variant: RCardVariant.danger,
                            margin: const EdgeInsetsDirectional.only(
                              bottom: 12,
                            ),
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${l10n.importIssueLabel}: ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  TextSpan(
                                    text: importIssueLabel(l10n, card),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.dangerInk,
                              ),
                            ),
                          ),
                          RCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                RTextField(
                                  label: l10n.importQuestionLabel,
                                  controller: _question,
                                  errorText: _questionError,
                                  minLines: 1,
                                  maxLines: 3,
                                  onChanged: (_) {
                                    if (_questionError != null) {
                                      setState(() => _questionError = null);
                                    }
                                  },
                                ),
                                const SizedBox(height: 12),
                                RTextField(
                                  label: l10n.importAnswerLabel,
                                  hint: l10n.importAnswerHint,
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
                                  label: l10n.importHintLabel,
                                  controller: _hint,
                                  maxLines: 2,
                                ),
                                const SizedBox(height: 12),
                                RTextField(
                                  label: l10n.importSourceLabel,
                                  controller: _source,
                                ),
                                const SizedBox(height: 12),
                                RTextField(
                                  label: l10n.importTagsLabel,
                                  helperText: l10n.importTagsHelper,
                                  controller: _tags,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
              if (card != null) ...[
                const SizedBox(height: 10),
                RButton(label: l10n.importSaveCard, onPressed: _save),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
