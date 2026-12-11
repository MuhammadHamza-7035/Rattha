import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_modal.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/importer/domain/markdown_card_parser.dart';
import 'package:rattha/features/importer/importer_providers.dart';
import 'package:rattha/features/importer/presentation/import_session_notifier.dart';
import 'package:rattha/features/importer/presentation/screens/import_fix_card_screen.dart';
import 'package:rattha/features/importer/presentation/widgets/import_dialogs.dart';
import 'package:rattha/features/importer/presentation/widgets/import_preview_widgets.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 10 — validated preview of the parsed Markdown.
///
/// The Merge / Replace / Create copy question (screen 13) and the deck-name
/// dialog (screen 12) are shown from here, once per import.
class ImportPreviewScreen extends ConsumerStatefulWidget {
  const ImportPreviewScreen({super.key});

  @override
  ConsumerState<ImportPreviewScreen> createState() =>
      _ImportPreviewScreenState();
}

class _ImportPreviewScreenState extends ConsumerState<ImportPreviewScreen> {
  late final TextEditingController _nameController = TextEditingController(
    text: _rootName(ref.read(importSessionNotifierProvider).preview),
  );
  bool _dialogScheduled = false;
  bool _nameDialogOpen = false;
  bool _namePrompted = false;
  bool _sameNameDialogOpen = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  static String _rootName(ImportPreview? preview) {
    if (preview == null || preview.tree.isEmpty) return '';
    return preview.tree.first.name;
  }

  static String? _conflictName(
    ImportPreview preview,
    Set<String> existingNames,
  ) {
    for (final root in preview.tree) {
      final name = root.name.trim();
      if (name.isEmpty) continue;
      if (existingNames.contains(name.toLowerCase())) return name;
    }
    return null;
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutePaths.importInput);
    }
  }

  void _scheduleDialogs(ImportSessionState state, Set<String>? existingNames) {
    if (_dialogScheduled || _nameDialogOpen || _sameNameDialogOpen) return;
    _dialogScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _dialogScheduled = false;
      if (!mounted) return;
      final current = ref.read(importSessionNotifierProvider);
      final preview = current.preview;
      if (preview == null) return;

      if (!preview.hasTopHeading &&
          current.options.deckNameIfMissing.isEmpty &&
          !_namePrompted &&
          !_nameDialogOpen) {
        _namePrompted = true;
        _nameDialogOpen = true;
        final name = await showImportNameDeckDialog(
          context,
          initialName: _nameController.text,
        );
        _nameDialogOpen = false;
        if (name != null && mounted) {
          ref.read(importSessionNotifierProvider.notifier).renameRootDeck(name);
          _nameController.text = name;
        }
        return;
      }

      final conflict = existingNames == null
          ? null
          : _conflictName(preview, existingNames);
      if (conflict != null &&
          !current.sameNamePromptShown &&
          !_sameNameDialogOpen) {
        _sameNameDialogOpen = true;
        ref
            .read(importSessionNotifierProvider.notifier)
            .markSameNamePromptShown();
        final decision = await showImportSameNameDialog(
          context,
          deckName: conflict,
        );
        _sameNameDialogOpen = false;
        if (decision != null && mounted) {
          final notifier = ref.read(importSessionNotifierProvider.notifier);
          notifier.setOptions(
            ref
                .read(importSessionNotifierProvider)
                .options
                .copyWith(sameNameDecision: decision),
          );
        }
      }
    });
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context);
    final state = ref.read(importSessionNotifierProvider);
    final preview = state.preview;
    if (preview == null) return;

    final deckName = preview.tree.isEmpty ? '' : preview.tree.first.name.trim();
    if (deckName.isEmpty && state.options.deckNameIfMissing.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.importDeckNameRequired)));
      return;
    }
    if (!state.options.skipBad && preview.badCount > 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.importFixOrDeleteBad)));
      return;
    }

    try {
      final result = await ref
          .read(importSessionNotifierProvider.notifier)
          .commit();
      if (!mounted || result == null) return;
      context.go(AppRoutePaths.importSuccess);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.importCommitFailed)));
    }
  }

  Future<void> _showDuplicates(List<ParsedCard> duplicates) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;

    return showRBottomSheet<void>(
      context: context,
      child: RBottomSheet(
        title: l10n.importDuplicatesTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.importDuplicatesBody,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.muted,
              ),
            ),
            const SizedBox(height: 10),
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: duplicates.length,
                  itemBuilder: (context, index) {
                    final card = duplicates[index];
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: 8),
                      child: RCard(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          8,
                          12,
                          8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.importQuestionPrefix(card.question),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: colors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              importIssueLabel(l10n, card),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: colors.amberInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(importSessionNotifierProvider);
    final preview = state.preview;
    final existingNames = ref.watch(existingRootDeckNamesProvider).value;
    if (preview != null) _scheduleDialogs(state, existingNames);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 14),
          child: Column(
            children: [
              RTopBar(title: l10n.importPreviewTitle, onBack: _back),
              Expanded(
                child: preview == null
                    ? Center(
                        child: Text(
                          l10n.importNothingToImport,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: colors.muted,
                          ),
                        ),
                      )
                    : _PreviewBody(
                        preview: preview,
                        nameController: _nameController,
                        onNameChanged: (name) => ref
                            .read(importSessionNotifierProvider.notifier)
                            .renameRootDeck(name),
                        onEditCard: (card) => context.push(
                          AppRoutePaths.importFixCard,
                          extra: ImportFixTarget(
                            card: card,
                            number: importCardNumber(preview, card),
                          ),
                        ),
                        onDeleteCard: (card) => ref
                            .read(importSessionNotifierProvider.notifier)
                            .deleteCard(card),
                        onViewDuplicates: () => _showDuplicates([
                          for (final card in importAllCards(preview.tree))
                            if (card.status == ParsedCardStatus.duplicate) card,
                        ]),
                      ),
              ),
              if (preview != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: RButton(
                        label: state.options.skipBad
                            ? l10n.importSkipBadEnabled
                            : l10n.importSkipBad,
                        variant: RButtonVariant.secondary,
                        icon: state.options.skipBad ? Icons.check : null,
                        onPressed: state.isCommitting
                            ? null
                            : () => ref
                                  .read(importSessionNotifierProvider.notifier)
                                  .setSkipBad(!state.options.skipBad),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: RButton(
                        label: l10n.importCreateDeck,
                        onPressed: state.isCommitting ? null : _create,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewBody extends StatelessWidget {
  const _PreviewBody({
    required this.preview,
    required this.nameController,
    required this.onNameChanged,
    required this.onEditCard,
    required this.onDeleteCard,
    required this.onViewDuplicates,
  });

  final ImportPreview preview;
  final TextEditingController nameController;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<ParsedCard> onEditCard;
  final ValueChanged<ParsedCard> onDeleteCard;
  final VoidCallback onViewDuplicates;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final badCards = [
      for (final card in importAllCards(preview.tree))
        if (card.status == ParsedCardStatus.bad) card,
    ];

    return ListView(
      children: [
        RCard(
          variant: RCardVariant.amber,
          margin: const EdgeInsetsDirectional.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.importDeckName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: colors.amberInk,
                      ),
                    ),
                  ),
                  if (preview.hasTopHeading)
                    RPill(
                      label: l10n.importDeckNameAutoFilled,
                      kind: RPillKind.amber,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              RTextField(
                controller: nameController,
                onChanged: onNameChanged,
                hint: l10n.importDeckNameLabel,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: 10),
          child: ImportStatusPills(
            okCount: preview.okCount,
            badCount: preview.badCount,
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: 10),
          child: ImportDeckTree(tree: preview.tree),
        ),
        if (preview.duplicateCount > 0)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 10),
            child: ImportDuplicateRow(
              count: preview.duplicateCount,
              onView: onViewDuplicates,
            ),
          ),
        if (badCards.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 4),
            child: Column(
              children: [
                for (final card in badCards)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 8),
                    child: ImportBadCardTile(
                      card: card,
                      number: importCardNumber(preview, card),
                      onEdit: () => onEditCard(card),
                      onDelete: () => onDeleteCard(card),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
