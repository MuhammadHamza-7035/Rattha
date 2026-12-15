import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_colors.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/core/widgets/r_switch.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/decks/presentation/deck_settings_notifier.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 17 — new-card / review limits, shuffling, and target retention.
class DeckSettingsScreen extends ConsumerWidget {
  const DeckSettingsScreen({super.key, required this.deckId});

  final String deckId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(deckSettingsProvider(deckId));

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 40),
          children: [
            RTopBar(
              title: l10n.deckSettingsTitle,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            async.when(
              loading: () => const SizedBox(height: 80),
              error: (error, stackTrace) => Text(
                l10n.deckNotFound,
                style: TextStyle(color: context.colors.muted),
              ),
              data: (state) => _SettingsForm(deckId: deckId, state: state),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsForm extends ConsumerWidget {
  const _SettingsForm({required this.deckId, required this.state});

  final String deckId;
  final DeckSettingsState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(deckSettingsProvider(deckId).notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InheritanceCard(deckId: deckId, state: state),
        const SizedBox(height: 12),
        RCard(
          margin: const EdgeInsetsDirectional.only(bottom: 12),
          child: Column(
            children: [
              _NumberRow(
                label: l10n.deckSettingsNewPerDay,
                value: state.newPerDay,
                onChanged: notifier.setNewPerDay,
              ),
              const _RowDivider(),
              _NumberRow(
                label: l10n.deckSettingsMaxReviews,
                value: state.maxReviewsPerDay,
                onChanged: notifier.setMaxReviewsPerDay,
              ),
              const _RowDivider(),
              _ToggleRow(
                label: l10n.deckSettingsShuffleNew,
                value: state.shuffleNew,
                onChanged: notifier.setShuffleNew,
              ),
              const _RowDivider(),
              _ToggleRow(
                label: l10n.deckSettingsShuffleReviews,
                value: state.shuffleReviews,
                onChanged: notifier.setShuffleReviews,
              ),
            ],
          ),
        ),
        _RetentionCard(
          initialPercent: state.targetRetentionPercent,
          onChanged: (percent) => notifier.setTargetRetention(percent / 100),
        ),
      ],
    );
  }
}

class _InheritanceCard extends ConsumerWidget {
  const _InheritanceCard({required this.deckId, required this.state});

  final String deckId;
  final DeckSettingsState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);

    final String title;
    final String body;
    if (state.isCustom) {
      title = l10n.deckSettingsCustom;
      body = l10n.deckSettingsCustomBody;
    } else if (state.parentName != null) {
      title = l10n.deckSettingsInherited(state.parentName!);
      body = l10n.deckSettingsInheritedBody;
    } else if (state.deck.parentId != null) {
      title = l10n.deckSettingsInheritedFallback;
      body = l10n.deckSettingsInheritedBody;
    } else {
      title = l10n.deckSettingsDefaults;
      body = l10n.deckSettingsDefaultsBody;
    }

    return RCard(
      variant: state.isCustom ? RCardVariant.flat : RCardVariant.tonal,
      margin: const EdgeInsetsDirectional.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: state.isCustom ? colors.ink : colors.tealInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (!state.isCustom) ...[
            const SizedBox(width: 8),
            RButton(
              label: l10n.deckSettingsCustomize,
              variant: RButtonVariant.secondary,
              expand: false,
              onPressed: () =>
                  ref.read(deckSettingsProvider(deckId).notifier).customize(),
            ),
          ],
        ],
      ),
    );
  }
}

class _NumberRow extends StatelessWidget {
  const _NumberRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: colors.ink,
            ),
          ),
        ),
        RIconButton(
          icon: Icons.remove,
          semanticLabel: '$label -',
          onPressed: value > 0 ? () => onChanged(value - 1) : null,
        ),
        SizedBox(
          width: 44,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: colors.ink,
            ),
          ),
        ),
        RIconButton(
          icon: Icons.add,
          semanticLabel: '$label +',
          onPressed: () => onChanged(value + 1),
        ),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: context.colors.ink,
            ),
          ),
        ),
        RSwitch(value: value, onChanged: onChanged, semanticLabel: label),
      ],
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(height: 15, thickness: 1, color: context.colors.line);
  }
}

class _RetentionCard extends StatefulWidget {
  const _RetentionCard({required this.initialPercent, required this.onChanged});

  final int initialPercent;
  final ValueChanged<int> onChanged;

  @override
  State<_RetentionCard> createState() => _RetentionCardState();
}

class _RetentionCardState extends State<_RetentionCard> {
  late int _percent = widget.initialPercent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);

    return RCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.deckSettingsRetention,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: colors.ink,
                  ),
                ),
              ),
              RPill(
                label: l10n.deckRetentionPercent(_percent),
                kind: RPillKind.due,
              ),
            ],
          ),
          Slider(
            value: _percent.toDouble(),
            min: 70,
            max: 97,
            divisions: 27,
            activeColor: colors.teal,
            inactiveColor: colors.line,
            label: l10n.deckRetentionPercent(_percent),
            semanticFormatterCallback: (value) =>
                l10n.deckRetentionPercent(value.round()),
            onChanged: (value) => setState(() => _percent = value.round()),
            onChangeEnd: (value) => widget.onChanged(value.round()),
          ),
          Row(
            children: [
              Text(l10n.deckRetentionPercent(70), style: _scaleStyle(colors)),
              const Spacer(),
              Text(l10n.deckRetentionPercent(97), style: _scaleStyle(colors)),
            ],
          ),
        ],
      ),
    );
  }

  TextStyle _scaleStyle(AppColors colors) =>
      TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: colors.muted);
}
