import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_modal.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Block confirmation (the 6th pop-up) in the P3/P5 visual style.
Future<bool> showBlockDialog({
  required BuildContext context,
  required String username,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await showRDialog<bool>(
    context: context,
    child: RDialog(
      title: l10n.blockTitle(username),
      message: l10n.blockBody,
      actions: [
        RButton(
          label: l10n.blockCancel,
          variant: RButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        RButton(
          label: l10n.blockConfirm,
          variant: RButtonVariant.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  return result ?? false;
}
