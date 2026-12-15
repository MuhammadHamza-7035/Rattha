import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Expandable deck tree used on the Home tab.
///
/// Each row shows the deck name plus due / new / learning pills. The chevron
/// expands nested decks; tapping the name opens the deck.
class HomeDeckTree extends StatefulWidget {
  const HomeDeckTree({super.key, required this.nodes, required this.onDeckTap});

  final List<DeckTreeNode> nodes;
  final ValueChanged<DeckTreeNode> onDeckTap;

  @override
  State<HomeDeckTree> createState() => _HomeDeckTreeState();
}

class _HomeDeckTreeState extends State<HomeDeckTree> {
  final Set<String> _expanded = <String>{};

  void _toggle(String deckId) {
    setState(() {
      if (!_expanded.remove(deckId)) {
        _expanded.add(deckId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(context.ratt.radiusSm),
        border: Border.all(color: colors.line, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [for (final node in widget.nodes) ..._nodeRows(node, 0)],
      ),
    );
  }

  List<Widget> _nodeRows(DeckTreeNode node, int depth) {
    final rows = <Widget>[_row(node, depth)];
    if (_expanded.contains(node.deck.id)) {
      for (final child in node.children) {
        rows.addAll(_nodeRows(child, depth + 1));
      }
    }
    return rows;
  }

  Widget _row(DeckTreeNode node, int depth) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final hasChildren = node.children.isNotEmpty;
    final expanded = _expanded.contains(node.deck.id);

    final row = Row(
      children: [
        if (hasChildren)
          SizedBox(
            width: 48,
            height: 48,
            child: Semantics(
              button: true,
              label: expanded ? l10n.homeCollapseDeck : l10n.homeExpandDeck,
              child: InkWell(
                onTap: () => _toggle(node.deck.id),
                child: Center(
                  child: Icon(
                    expanded ? Icons.expand_more : Icons.chevron_right,
                    size: 20,
                    color: colors.muted,
                  ),
                ),
              ),
            ),
          )
        else
          const SizedBox(width: 12),
        Expanded(
          child: Semantics(
            button: true,
            label: node.deck.name,
            child: InkWell(
              onTap: () => widget.onDeckTap(node),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(vertical: 14),
                child: Text(
                  node.deck.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: depth == 0 ? 13 : 12,
                    fontWeight: FontWeight.w900,
                    color: colors.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (node.dueCount > 0)
          _DeckCountPill(
            count: node.dueCount,
            kind: RPillKind.due,
            semanticLabel: l10n.homeDuePill,
          ),
        if (node.newCount > 0)
          _DeckCountPill(
            count: node.newCount,
            kind: RPillKind.newCard,
            semanticLabel: l10n.homeNewPill,
          ),
        if (node.learningCount > 0)
          _DeckCountPill(
            count: node.learningCount,
            kind: RPillKind.learning,
            semanticLabel: l10n.homeLearningPill,
          ),
      ],
    );

    return Container(
      padding: EdgeInsetsDirectional.only(start: 4.0 + depth * 14, end: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.line, width: 1)),
      ),
      child: row,
    );
  }
}

class _DeckCountPill extends StatelessWidget {
  const _DeckCountPill({
    required this.count,
    required this.kind,
    required this.semanticLabel,
  });

  final int count;
  final RPillKind kind;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Semantics(
        label: '$semanticLabel: $count',
        child: ExcludeSemantics(
          child: RPill(label: '$count', kind: kind),
        ),
      ),
    );
  }
}
