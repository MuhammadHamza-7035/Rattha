import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/di/providers.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/l10n/app_localizations.dart';

final _nextDueProvider = FutureProvider.autoDispose<DateTime?>((ref) {
  return ref.watch(getNextDueTimeProvider)(now: DateTime.now());
});

/// Screen 20 — cozy empty state when nothing is due.
class NothingDueScreen extends ConsumerWidget {
  const NothingDueScreen({super.key, this.deckId, this.tag});

  /// Deck to study if the user taps "Study anyway"; `null` means all decks.
  final String? deckId;

  /// Tag to study if the user taps "Study anyway"; `null` means no tag.
  final String? tag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final nextDue = ref.watch(_nextDueProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 14),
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
                      const SizedBox(height: 10),
                      Text(
                        l10n.nothingDueTitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: colors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.nothingDueBody,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                          color: colors.muted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      nextDue.when(
                        data: (due) => RPill(
                          label: due == null
                              ? l10n.nothingDueNoCards
                              : l10n.nothingDueNext(_untilLabel(due)),
                          kind: RPillKind.due,
                          icon: due == null ? null : Icons.schedule,
                        ),
                        loading: () => const SizedBox(height: 24),
                        error: (error, stackTrace) =>
                            const SizedBox(height: 24),
                      ),
                    ],
                  ),
                ),
              ),
              RButton(
                label: l10n.studyAnyway,
                icon: Icons.bolt,
                variant: RButtonVariant.tonal,
                onPressed: () => context.pushReplacementNamed(
                  AppRouteNames.study,
                  queryParameters: {
                    'deck': deckId ?? 'all',
                    'anyway': 'true',
                    if (tag != null) 'mode': 'tag',
                    'tag': ?tag,
                  },
                ),
              ),
              const SizedBox(height: 10),
              RButton(
                label: l10n.studyBackToHome,
                variant: RButtonVariant.secondary,
                onPressed: () => context.go(AppRoutePaths.home),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _untilLabel(DateTime due) {
  final difference = due.difference(DateTime.now());
  if (difference.isNegative) return '0m';
  if (difference.inDays > 0) {
    return '${difference.inDays}d '
        '${difference.inHours.remainder(24)}h';
  }
  if (difference.inHours > 0) {
    return '${difference.inHours}h '
        '${difference.inMinutes.remainder(60)}m';
  }
  return '${difference.inMinutes}m';
}
