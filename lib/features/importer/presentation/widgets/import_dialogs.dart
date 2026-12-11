import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_modal.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/features/importer/domain/import_use_cases.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 12 — asks for a deck name when the Markdown had no `#` heading.
Future<String?> showImportNameDeckDialog(
  BuildContext context, {
  String initialName = '',
}) {
  return showRDialog<String>(
    context: context,
    child: Material(
      type: MaterialType.transparency,
      child: ImportNameDeckDialog(initialName: initialName),
    ),
  );
}

class ImportNameDeckDialog extends StatefulWidget {
  const ImportNameDeckDialog({super.key, this.initialName = ''});

  final String initialName;

  @override
  State<ImportNameDeckDialog> createState() => _ImportNameDeckDialogState();
}

class _ImportNameDeckDialogState extends State<ImportNameDeckDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _continue() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(
        () => _error = AppLocalizations.of(context).importDeckNameRequired,
      );
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return RDialog(
      title: l10n.importNameDeckTitle,
      message: l10n.importNameDeckBody,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          RPill(
            label: l10n.importNameDeckBadge,
            kind: RPillKind.amber,
            icon: Icons.priority_high,
          ),
          const SizedBox(height: 10),
          RTextField(
            label: l10n.importDeckNameLabel,
            controller: _controller,
            errorText: _error,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _error = null),
          ),
        ],
      ),
      actions: [
        RButton(
          label: l10n.importCancel,
          variant: RButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        RButton(label: l10n.importContinue, onPressed: _continue),
      ],
    );
  }
}

/// Screen 13 — Merge / Replace / Create copy, asked once per import.
Future<SameNameDecision?> showImportSameNameDialog(
  BuildContext context, {
  required String deckName,
}) {
  return showRDialog<SameNameDecision>(
    context: context,
    child: ImportSameNameDialog(deckName: deckName),
  );
}

class ImportSameNameDialog extends StatefulWidget {
  const ImportSameNameDialog({super.key, required this.deckName});

  final String deckName;

  @override
  State<ImportSameNameDialog> createState() => _ImportSameNameDialogState();
}

class _ImportSameNameDialogState extends State<ImportSameNameDialog> {
  SameNameDecision _decision = SameNameDecision.merge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return RDialog(
      title: l10n.importSameNameTitle(widget.deckName),
      message: l10n.importSameNameBody,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SameNameChoice(
            value: SameNameDecision.merge,
            selected: _decision == SameNameDecision.merge,
            title: l10n.importMerge,
            subtitle: l10n.importMergeBody,
            variant: RCardVariant.tonal,
            onSelected: _select,
          ),
          _SameNameChoice(
            value: SameNameDecision.replace,
            selected: _decision == SameNameDecision.replace,
            title: l10n.importReplace,
            subtitle: l10n.importReplaceBody,
            variant: RCardVariant.danger,
            warning: l10n.importLosesProgress,
            onSelected: _select,
          ),
          _SameNameChoice(
            value: SameNameDecision.copy,
            selected: _decision == SameNameDecision.copy,
            title: l10n.importCreateCopy,
            subtitle: l10n.importCreateCopyBody(widget.deckName),
            variant: RCardVariant.flat,
            onSelected: _select,
          ),
        ],
      ),
      actions: [
        RButton(
          label: l10n.importConfirmChoice,
          onPressed: () => Navigator.of(context).pop(_decision),
        ),
      ],
    );
  }

  void _select(SameNameDecision decision) {
    setState(() => _decision = decision);
  }
}

class _SameNameChoice extends StatelessWidget {
  const _SameNameChoice({
    required this.value,
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.variant,
    required this.onSelected,
    this.warning,
  });

  final SameNameDecision value;
  final bool selected;
  final String title;
  final String subtitle;
  final RCardVariant variant;
  final String? warning;
  final ValueChanged<SameNameDecision> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(bottom: 8),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(context.ratt.radius),
            onTap: () => onSelected(value),
            child: RCard(
              variant: variant,
              padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 20,
                    color: colors.teal,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: colors.ink,
                                ),
                              ),
                            ),
                            if (warning != null) _DangerPill(label: warning!),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                            color: colors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Red pill used only for the "loses progress" warning on screen 13.
class _DangerPill extends StatelessWidget {
  const _DangerPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 9,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: colors.danger,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          height: 1.2,
          color: colors.btnPrimaryInk,
        ),
      ),
    );
  }
}
