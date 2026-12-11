import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_chip.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/features/importer/domain/markdown_card_parser.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Short, localized reason shown for a flagged card.
String importIssueLabel(AppLocalizations l10n, ParsedCard card) {
  for (final issue in card.issues) {
    if (issue.contains('Answer is empty')) return l10n.importIssueAnswerEmpty;
    if (issue.contains('Question is empty')) {
      return l10n.importIssueQuestionEmpty;
    }
    if (issue.contains('Code fence')) return l10n.importIssueFenceOpen;
    if (issue.contains('Duplicate')) return l10n.importIssueDuplicate;
  }
  return l10n.importIssueGeneric;
}

/// 1-based card position across the whole imported tree, in document order.
int importCardNumber(ImportPreview preview, ParsedCard card) {
  var number = 0;
  for (final candidate in _walkCards(preview.tree)) {
    number++;
    if (identical(candidate, card)) return number;
  }
  return number;
}

/// Total number of cards in a node and all of its sub-decks.
int importNodeCardCount(ParsedDeckNode node) =>
    node.cards.length +
    node.children.fold(0, (total, child) => total + importNodeCardCount(child));

Iterable<ParsedCard> _walkCards(Iterable<ParsedDeckNode> nodes) sync* {
  for (final node in nodes) {
    yield* node.cards;
    yield* _walkCards(node.children);
  }
}

/// Every card in document order, across all sub-decks.
Iterable<ParsedCard> importAllCards(Iterable<ParsedDeckNode> tree) =>
    _walkCards(tree);

/// The `N cards OK` / `N need fixing` pills above the preview tree.
class ImportStatusPills extends StatelessWidget {
  const ImportStatusPills({
    super.key,
    required this.okCount,
    required this.badCount,
  });

  final int okCount;
  final int badCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        RPill(
          label: l10n.importCardsOkCount(okCount),
          kind: RPillKind.good,
          icon: Icons.check,
        ),
        if (badCount > 0)
          RPill(
            label: l10n.importCardsNeedFixing(badCount),
            kind: RPillKind.amber,
            icon: Icons.priority_high,
          ),
      ],
    );
  }
}

/// Read-only deck tree with per-deck card counts.
class ImportDeckTree extends StatelessWidget {
  const ImportDeckTree({super.key, required this.tree});

  final List<ParsedDeckNode> tree;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return RCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final node in tree) ..._nodes(context, node, 0, colors.muted),
        ],
      ),
    );
  }

  List<Widget> _nodes(
    BuildContext context,
    ParsedDeckNode node,
    int depth,
    Color mutedColor,
  ) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final displayName = node.name.trim().isEmpty
        ? l10n.importDeckName
        : node.name;

    return [
      Padding(
        padding: EdgeInsetsDirectional.only(
          start: 14.0 * depth,
          top: 4,
          bottom: 4,
        ),
        child: Row(
          children: [
            Icon(
              depth == 0 ? Icons.expand_more : Icons.subdirectory_arrow_right,
              size: depth == 0 ? 18 : 14,
              color: mutedColor,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: depth == 0 ? 13 : 12,
                  fontWeight: depth == 0 ? FontWeight.w900 : FontWeight.w700,
                  color: colors.ink,
                ),
              ),
            ),
            Text(
              '${importNodeCardCount(node)}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: mutedColor,
              ),
            ),
          ],
        ),
      ),
      for (final child in node.children)
        ..._nodes(context, child, depth + 1, mutedColor),
    ];
  }
}

/// Amber row that summarises value and lets the user view the duplicate cards.
class ImportDuplicateRow extends StatelessWidget {
  const ImportDuplicateRow({
    super.key,
    required this.count,
    required this.onView,
  });

  final int count;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);

    return RCard(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 8, 6),
      child: Row(
        children: [
          Icon(Icons.content_copy, size: 16, color: colors.amberInk),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.importDuplicatesFound(count),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: colors.ink,
              ),
            ),
          ),
          RChip(label: l10n.importView, onSelected: (_) => onView()),
        ],
      ),
    );
  }
}

/// One flagged card with its Edit / Delete actions.
class ImportBadCardTile extends StatelessWidget {
  const ImportBadCardTile({
    super.key,
    required this.card,
    required this.number,
    required this.onEdit,
    required this.onDelete,
  });

  final ParsedCard card;
  final int number;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final question = card.question.trim().isEmpty
        ? l10n.importIssueQuestionEmpty
        : card.question;

    return RCard(
      variant: RCardVariant.danger,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.importCardIssueHeader(number, importIssueLabel(l10n, card)),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: colors.dangerInk,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            l10n.importQuestionPrefix(question),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.35,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            children: [
              RChip(
                label: l10n.importEdit,
                selected: true,
                onSelected: (_) => onEdit(),
              ),
              RChip(label: l10n.importDelete, onSelected: (_) => onDelete()),
            ],
          ),
        ],
      ),
    );
  }
}
