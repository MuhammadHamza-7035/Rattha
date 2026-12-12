import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_chip.dart';
import 'package:rattha/core/widgets/r_modal.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/decks/presentation/deck_detail_notifier.dart';
import 'package:rattha/features/decks/presentation/deck_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 15 — one deck with its counts, searchable card list, and deletion.
class DeckDetailScreen extends ConsumerWidget {
  const DeckDetailScreen({super.key, required this.deckId});

  final String deckId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tree = ref.watch(deckTreeProvider);
    final node = tree.value == null ? null : findDeckNode(tree.value!, deckId);
    final detail = ref.watch(deckDetailProvider(deckId));
    final notifier = ref.read(deckDetailProvider(deckId).notifier);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 40),
          children: [
            RTopBar(
              title: node?.deck.name ?? '',
              onBack: () => Navigator.of(context).maybePop(),
              actions: [
                RIconButton(
                  icon: Icons.settings,
                  semanticLabel: l10n.deckSettingsTooltip,
                  onPressed: () => context.pushNamed(
                    AppRouteNames.deckSettings,
                    pathParameters: {'id': deckId},
                  ),
                ),
                RIconButton(
                  icon: Icons.delete_outline,
                  semanticLabel: l10n.deckDeleteTooltip,
                  onPressed: () => _confirmDelete(
                    context,
                    ref,
                    deckName: node?.deck.name ?? '',
                    cardCount: detail.entries.length,
                  ),
                ),
              ],
            ),
            _StudyCard(
              dueCount: node?.dueCount ?? 0,
              newCount: node?.newCount ?? 0,
              learningCount: node?.learningCount ?? 0,
              onStudy: () => _openStudy(
                context,
                anyway:
                    (node?.dueCount ?? 0) +
                        (node?.newCount ?? 0) +
                        (node?.learningCount ?? 0) ==
                    0,
              ),
            ),
            const SizedBox(height: 14),
            RTextField(
              hint: l10n.deckSearchHint,
              prefixIcon: Icon(
                Icons.search,
                size: 18,
                color: context.colors.muted,
              ),
              onChanged: notifier.setQuery,
            ),
            const SizedBox(height: 6),
            _TagFilters(
              tags: detail.tags,
              selectedTag: detail.tag,
              onSelected: notifier.setTag,
            ),
            const SizedBox(height: 8),
            if (detail.hasError)
              _EmptyLine(text: l10n.deckNotFound)
            else if (detail.visibleEntries.isEmpty)
              _EmptyLine(
                text: detail.entries.isEmpty
                    ? l10n.deckNoCards
                    : l10n.deckEmptyCards,
              )
            else
              for (final entry in detail.visibleEntries)
                _CardRow(
                  entry: entry,
                  onTap: () => context.pushNamed(
                    AppRouteNames.cardDetail,
                    pathParameters: {'id': entry.card.id},
                  ),
                ),
          ],
        ),
      ),
    );
  }

  void _openStudy(BuildContext context, {required bool anyway}) {
    context.pushNamed(
      AppRouteNames.study,
      queryParameters: {'deck': deckId, if (anyway) 'anyway': 'true'},
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref, {
    required String deckName,
    required int cardCount,
  }) async {
    final confirmed = await showRBottomSheet<bool>(
      context: context,
      child: _DeleteDeckSheet(deckName: deckName, cardCount: cardCount),
    );
    if (confirmed != true || !context.mounted) return;
    await ref.read(deckDetailProvider(deckId).notifier).deleteDeck();
    if (!context.mounted) return;
    Navigator.of(context).maybePop();
  }
}

class _StudyCard extends StatelessWidget {
  const _StudyCard({
    required this.dueCount,
    required this.newCount,
    required this.learningCount,
    required this.onStudy,
  });

  final int dueCount;
  final int newCount;
  final int learningCount;
  final VoidCallback onStudy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = dueCount + newCount + learningCount;

    return RCard(
      variant: RCardVariant.stacked,
      padding: const EdgeInsetsDirectional.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              RPill(label: l10n.deckDuePill(dueCount), kind: RPillKind.due),
              RPill(label: l10n.deckNewPill(newCount), kind: RPillKind.newCard),
              RPill(
                label: l10n.deckLearningPill(learningCount),
                kind: RPillKind.learning,
              ),
            ],
          ),
          const SizedBox(height: 10),
          RButton(
            label: total == 0 ? l10n.deckStudyAnyway : l10n.deckStudy(total),
            icon: Icons.bolt,
            onPressed: onStudy,
          ),
        ],
      ),
    );
  }
}

class _TagFilters extends StatelessWidget {
  const _TagFilters({
    required this.tags,
    required this.selectedTag,
    required this.onSelected,
  });

  final List<String> tags;
  final String? selectedTag;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (tags.isEmpty) return const SizedBox(height: 6);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          RChip(
            label: l10n.deckTagAll,
            selected: selectedTag == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final tag in tags)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6),
              child: RChip(
                label: tag,
                selected: selectedTag == tag,
                onSelected: (selected) => onSelected(selected ? tag : null),
              ),
            ),
        ],
      ),
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({required this.entry, required this.onTap});

  final DeckCardEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final note = entry.note;

    final card = RCard(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      margin: const EdgeInsetsDirectional.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.question,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    height: 1.35,
                    color: colors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  note.answer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (note.reversed) ...[
            const SizedBox(width: 6),
            RPill(
              label: l10n.deckBadgeReversed,
              kind: RPillKind.due,
              icon: Icons.swap_horiz,
            ),
          ],
          if (entry.card.suspended) ...[
            const SizedBox(width: 6),
            RPill(
              label: l10n.deckBadgeSuspended,
              kind: RPillKind.muted,
              icon: Icons.pause,
            ),
          ],
        ],
      ),
    );

    return Semantics(
      button: true,
      label: note.question,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: entry.card.suspended
            ? Opacity(opacity: 0.75, child: card)
            : card,
      ),
    );
  }
}

class _EmptyLine extends StatelessWidget {
  const _EmptyLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 24),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: context.colors.muted,
        ),
      ),
    );
  }
}

class _DeleteDeckSheet extends StatelessWidget {
  const _DeleteDeckSheet({required this.deckName, required this.cardCount});

  final String deckName;
  final int cardCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);

    return RBottomSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 9,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: colors.danger,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              l10n.deckDeleteDestructive,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: colors.screen,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.deckDeleteTitle(deckName),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.deckDeleteBody(cardCount),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.5,
              color: colors.muted,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: RButton(
                  label: l10n.commonCancel,
                  variant: RButtonVariant.secondary,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: RButton(
                  label: l10n.deckDeleteConfirm,
                  variant: RButtonVariant.danger,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
