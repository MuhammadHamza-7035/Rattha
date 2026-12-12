import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/di/providers.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/confetti_overlay.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/features/decks/domain/deck_domain.dart';
import 'package:rattha/features/importer/domain/markdown_card_parser.dart';
import 'package:rattha/features/importer/presentation/import_session_notifier.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 14 — festive summary after a deck was created.
class ImportSuccessScreen extends ConsumerWidget {
  const ImportSuccessScreen({super.key});

  int _subDeckCount(List<ParsedDeckNode> tree) => tree.fold(
    0,
    (total, node) =>
        total + node.children.length + _subDeckCount(node.children),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(importSessionNotifierProvider);
    final preview = state.preview;
    final cardsAdded = state.result?.importedCards ?? 0;
    final subDecks = preview == null ? 0 : _subDeckCount(preview.tree);
    final duplicates = preview?.duplicateCount ?? 0;

    return ConfettiOverlay(
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 14),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        SvgPicture.asset(
                          'assets/svg/flip_spark.svg',
                          width: 175,
                          height: 115,
                          excludeFromSemantics: true,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.importSuccessTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                            letterSpacing: -0.8,
                            color: colors.ink,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            RPill(
                              label: l10n.importCardsAdded(cardsAdded),
                              kind: RPillKind.good,
                            ),
                            RPill(
                              label: l10n.importSubDecks(subDecks),
                              kind: RPillKind.due,
                            ),
                            if (duplicates > 0)
                              RPill(
                                label: l10n.importDuplicatesSkipped(duplicates),
                                kind: RPillKind.amber,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                RButton(
                  label: l10n.importStudyNow,
                  icon: Icons.bolt,
                  onPressed: () => _studyNow(context, ref),
                ),
                const SizedBox(height: 10),
                RButton(
                  label: l10n.importBackToHome,
                  variant: RButtonVariant.secondary,
                  onPressed: () {
                    context.go(AppRoutePaths.home);
                    ref.read(importSessionNotifierProvider.notifier).reset();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _studyNow(BuildContext context, WidgetRef ref) async {
    final result = ref.read(importSessionNotifierProvider).result;
    String? deckId;
    if (result != null && result.deckNames.isNotEmpty) {
      final nodes = await ref.read(deckRepositoryProvider).watchTree().first;
      deckId = _findDeckId(nodes, result.deckNames.first);
    }
    if (!context.mounted) return;
    context.pushReplacementNamed(
      AppRouteNames.study,
      queryParameters: {'deck': deckId ?? 'all'},
    );
    ref.read(importSessionNotifierProvider.notifier).reset();
  }

  String? _findDeckId(List<DeckTreeNode> nodes, String name) {
    for (final node in nodes) {
      if (node.deck.name == name) return node.deck.id;
      final nested = _findDeckId(node.children, name);
      if (nested != null) return nested;
    }
    return null;
  }
}
