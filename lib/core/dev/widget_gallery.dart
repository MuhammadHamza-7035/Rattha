import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/theme/theme_controller.dart';
import 'package:rattha/core/widgets/badge_medal.dart';
import 'package:rattha/core/widgets/code_block.dart';
import 'package:rattha/core/widgets/confetti_overlay.dart';
import 'package:rattha/core/widgets/r_avatar.dart';
import 'package:rattha/core/widgets/r_bottom_nav.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_chip.dart';
import 'package:rattha/core/widgets/r_modal.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/core/widgets/r_progress_bar.dart';
import 'package:rattha/core/widgets/r_segmented.dart';
import 'package:rattha/core/widgets/r_switch.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/core/widgets/rating_button.dart';
import 'package:rattha/core/widgets/streak_flame.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Temporary developer gallery for P01. Route-less: point `home:` at
/// [WidgetGallery] in `app.dart` to inspect every shared widget.
class WidgetGallery extends ConsumerStatefulWidget {
  const WidgetGallery({super.key});

  @override
  ConsumerState<WidgetGallery> createState() => _WidgetGalleryState();
}

class _WidgetGalleryState extends ConsumerState<WidgetGallery> {
  int _navIndex = 0;
  int _segmentIndex = 0;
  bool _chipSelected = true;
  bool _switchOn = true;
  bool _confetti = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(themeControllerProvider);

    return Scaffold(
      backgroundColor: colors.screen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 18, 32),
          children: [
            RTopBar(
              title: 'Widget gallery',
              subtitle: 'P01 · dev-only',
              onBack: () {},
              actions: [
                RIconButton(
                  icon: Icons.settings_outlined,
                  semanticLabel: 'Settings',
                  onPressed: () {},
                ),
              ],
            ),
            RSegmented(
              segments: [
                l10n.themeSystem,
                l10n.themePaper,
                l10n.themeSlate,
                l10n.themeSepia,
              ],
              selectedIndex: mode.index,
              onChanged: (index) => ref
                  .read(themeControllerProvider.notifier)
                  .setMode(AppThemeMode.values[index]),
            ),
            const SizedBox(height: 22),
            _Section(
              title: 'RButton',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RButton(label: 'Primary', onPressed: () {}),
                  const SizedBox(height: 8),
                  RButton(
                    label: 'Amber',
                    variant: RButtonVariant.amber,
                    icon: Icons.bolt,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 8),
                  RButton(
                    label: 'Secondary',
                    variant: RButtonVariant.secondary,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 8),
                  RButton(
                    label: 'Tonal',
                    variant: RButtonVariant.tonal,
                    icon: Icons.auto_awesome,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 8),
                  RButton(
                    label: 'Danger',
                    variant: RButtonVariant.danger,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: RButton(
                      label: 'Text button',
                      variant: RButtonVariant.text,
                      expand: false,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _Section(
              title: 'RCard',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RCard(
                    child: _CardCopy(
                      title: 'Flat card',
                      body: 'Surface with a 2 px line and 22 px radius.',
                    ),
                  ),
                  SizedBox(height: 10),
                  RCard(
                    variant: RCardVariant.tonal,
                    child: _CardCopy(
                      title: 'Tonal card',
                      body: 'Mint tint for gentle emphasis.',
                    ),
                  ),
                  SizedBox(height: 10),
                  RCard(
                    variant: RCardVariant.amber,
                    child: _CardCopy(
                      title: 'Amber card',
                      body: 'Warm highlight for streaks and tips.',
                    ),
                  ),
                  SizedBox(height: 10),
                  RCard(
                    variant: RCardVariant.danger,
                    child: _CardCopy(
                      title: 'Danger card',
                      body: 'Destructive confirmations only.',
                    ),
                  ),
                  SizedBox(height: 4),
                  RCard(
                    variant: RCardVariant.stacked,
                    child: _CardCopy(
                      title: 'Stacked card',
                      body: 'Index-card depth used on the study screen.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _Section(
              title: 'RPill · RChip',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      RPill(label: 'Due 12', kind: RPillKind.due),
                      RPill(label: 'New', kind: RPillKind.newCard),
                      RPill(label: 'Learning', kind: RPillKind.learning),
                      RPill(label: 'Amber', kind: RPillKind.amber),
                      RPill(label: 'Good', kind: RPillKind.good),
                      RPill(label: 'Muted', kind: RPillKind.muted),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    children: [
                      RChip(
                        label: 'Selected chip',
                        selected: _chipSelected,
                        onSelected: (value) =>
                            setState(() => _chipSelected = value),
                      ),
                      RChip(
                        label: 'Static chip',
                        selected: false,
                        onSelected: (value) {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _Section(
              title: 'RSegmented · RSwitch',
              child: Column(
                children: [
                  RSegmented(
                    segments: const ['All', 'Due', 'New'],
                    selectedIndex: _segmentIndex,
                    onChanged: (index) => setState(() => _segmentIndex = index),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Daily reminder',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      RSwitch(
                        value: _switchOn,
                        semanticLabel: 'Daily reminder',
                        onChanged: (value) => setState(() => _switchOn = value),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _Section(
              title: 'RTextField',
              child: Column(
                children: [
                  RTextField(
                    label: 'Deck name',
                    hint: 'e.g. Biology — Cell structure',
                  ),
                  SizedBox(height: 10),
                  RTextField(
                    label: 'Import markdown',
                    hint: '# Card front',
                    minLines: 3,
                    maxLines: 5,
                  ),
                  SizedBox(height: 10),
                  RTextField(
                    label: 'Error state',
                    hint: 'Required field',
                    errorText: 'This field is required.',
                  ),
                  SizedBox(height: 10),
                  RTextField(
                    label: 'Helper state',
                    hint: 'Good helper',
                    helperText: 'Looks good.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _Section(
              title: 'RProgressBar',
              child: Column(
                children: [
                  RProgressBar(value: 0.62, semanticLabel: 'Deck progress'),
                  SizedBox(height: 10),
                  RProgressBar(
                    value: 0.38,
                    variant: RProgressVariant.amber,
                    semanticLabel: 'Daily goal',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _Section(
              title: 'RBottomNav',
              child: RBottomNav(
                currentIndex: _navIndex,
                onTap: (index) => setState(() => _navIndex = index),
                items: const [
                  RBottomNavItem(icon: Icons.home_rounded, label: 'Home'),
                  RBottomNavItem(
                    icon: Icons.style_rounded,
                    label: 'Decks',
                    showDot: true,
                  ),
                  RBottomNavItem(
                    icon: Icons.emoji_events_rounded,
                    label: 'Ranks',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _Section(
              title: 'RAvatar',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final id in rAvatarIds) RAvatar(avatarId: id, size: 48),
                  const RAvatar(avatarId: 'owl', size: 40, selected: true),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _Section(
              title: 'RatingButton',
              child: Row(
                children: [
                  Expanded(
                    child: RatingButton(
                      rating: Rating.again,
                      label: l10n.ratingAgain,
                      timeLabel: '1m',
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: RatingButton(
                      rating: Rating.hard,
                      label: l10n.ratingHard,
                      timeLabel: '6m',
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: RatingButton(
                      rating: Rating.good,
                      label: l10n.ratingGood,
                      timeLabel: '10m',
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: RatingButton(
                      rating: Rating.easy,
                      label: l10n.ratingEasy,
                      timeLabel: '4d',
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _Section(
              title: 'CodeBlock',
              child: CodeBlock(
                code:
                    'final cards = deck.cards.where(\n'
                    '  (card) => card.due <= now,\n'
                    ');\n'
                    'schedule(cards);',
              ),
            ),
            const SizedBox(height: 22),
            _Section(
              title: 'BadgeMedal · StreakFlame',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tier in BadgeTier.values)
                        BadgeMedal(tier: tier),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      StreakFlame(count: 7),
                      SizedBox(width: 16),
                      StreakFlame(count: 128),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _Section(
              title: 'RDialog · RBottomSheet',
              child: Column(
                children: [
                  RButton(
                    label: 'Open dialog',
                    variant: RButtonVariant.secondary,
                    onPressed: () => showRDialog<void>(
                      context: context,
                      child: RDialog(
                        title: 'Delete deck?',
                        message:
                            'This removes the deck and its cards from this '
                            'device.',
                        actions: [
                          RButton(
                            label: 'Cancel',
                            variant: RButtonVariant.secondary,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          RButton(
                            label: 'Delete',
                            variant: RButtonVariant.danger,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  RButton(
                    label: 'Open bottom sheet',
                    variant: RButtonVariant.tonal,
                    onPressed: () => showRBottomSheet<void>(
                      context: context,
                      child: RBottomSheet(
                        title: 'Card options',
                        child: Column(
                          children: [
                            RButton(
                              label: 'A+ Text size',
                              variant: RButtonVariant.secondary,
                              icon: Icons.text_increase,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(height: 8),
                            RButton(
                              label: 'Suspend card',
                              variant: RButtonVariant.danger,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _Section(
              title: 'ConfettiOverlay',
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Playing',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      RSwitch(
                        value: _confetti,
                        semanticLabel: 'Confetti',
                        onChanged: (value) => setState(() => _confetti = value),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ConfettiOverlay(
                    playing: _confetti,
                    child: const RCard(
                      variant: RCardVariant.amber,
                      child: SizedBox(
                        height: 96,
                        child: Center(
                          child: Text(
                            'Level up!',
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _Section(
              title: 'SVG assets',
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/svg/r_card_icon.svg',
                    width: 64,
                    height: 64,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SvgPicture.asset(
                      'assets/svg/flip_spark.svg',
                      height: 84,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
            color: colors.muted,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _CardCopy extends StatelessWidget {
  const _CardCopy({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 3),
        Text(body, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
