import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/importer/importer_providers.dart';
import 'package:rattha/features/importer/presentation/import_session_notifier.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 08 — explains the Markdown import and copies the AI prompt.
class ImportStartScreen extends ConsumerStatefulWidget {
  const ImportStartScreen({super.key});

  @override
  ConsumerState<ImportStartScreen> createState() => _ImportStartScreenState();
}

class _ImportStartScreenState extends ConsumerState<ImportStartScreen> {
  @override
  void initState() {
    super.initState();
    // A finished import should not leak into the next one.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(importSessionNotifierProvider).result != null) {
        ref.read(importSessionNotifierProvider.notifier).reset();
      }
    });
  }

  Future<void> _copyPrompt() async {
    final l10n = AppLocalizations.of(context);
    final prompt = ref.read(buildCopyPromptProvider)();
    await Clipboard.setData(ClipboardData(text: prompt));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.importPromptCopied)));
  }

  void _goToInput() => context.push(AppRoutePaths.importInput);

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutePaths.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 14),
          child: Column(
            children: [
              RTopBar(title: l10n.importTitle, onBack: _back),
              Expanded(
                child: ListView(
                  children: [
                    RCard(
                      variant: RCardVariant.tonal,
                      margin: const EdgeInsetsDirectional.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.importMagicTitle,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: colors.tealInk,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.importMagicBody,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              height: 1.45,
                              color: colors.muted,
                            ),
                          ),
                          const SizedBox(height: 12),
                          RButton(
                            label: l10n.importCopyPrompt,
                            icon: Icons.content_copy,
                            onPressed: _copyPrompt,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: 16),
                      child: Column(
                        children: [
                          _HowToStep(
                            pill: '1',
                            kind: RPillKind.amber,
                            label: l10n.importStep1,
                          ),
                          const SizedBox(height: 8),
                          _HowToStep(
                            pill: '2',
                            kind: RPillKind.due,
                            label: l10n.importStep2,
                          ),
                          const SizedBox(height: 8),
                          _HowToStep(
                            pill: '3',
                            kind: RPillKind.good,
                            label: l10n.importStep3,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              RButton(
                label: l10n.importGoToPaste,
                variant: RButtonVariant.secondary,
                icon: Icons.arrow_forward,
                onPressed: _goToInput,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HowToStep extends StatelessWidget {
  const _HowToStep({
    required this.pill,
    required this.kind,
    required this.label,
  });

  final String pill;
  final RPillKind kind;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return RCard(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      child: Row(
        children: [
          RPill(label: pill, kind: kind),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: colors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
