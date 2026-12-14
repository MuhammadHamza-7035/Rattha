import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_modal.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/features/friends/domain/friend_models.dart';
import 'package:rattha/features/friends/friends_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Pop-up P5 — reason radios plus an optional 200-character note.
Future<bool> showReportDialog({
  required BuildContext context,
  required String reportedUid,
  required String username,
}) async {
  final result = await showRDialog<bool>(
    context: context,
    child: ReportDialog(reportedUid: reportedUid, username: username),
  );
  return result ?? false;
}

class ReportDialog extends ConsumerStatefulWidget {
  const ReportDialog({
    super.key,
    required this.reportedUid,
    required this.username,
  });

  final String reportedUid;
  final String username;

  @override
  ConsumerState<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends ConsumerState<ReportDialog> {
  final _note = TextEditingController();
  ReportReason _reason = ReportReason.offensiveUsername;
  String? _error;
  bool _submitting = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _onNoteChanged(String value) {
    if (value.length > maxReportNoteLength) {
      final trimmed = value.substring(0, maxReportNoteLength);
      _note.value = TextEditingValue(
        text: trimmed,
        selection: TextSelection.collapsed(offset: trimmed.length),
      );
    }
    setState(() {});
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (validateReportNote(_note.text) != null) {
      setState(() => _error = l10n.reportNoteTooLong);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(friendsRepositoryProvider)
          .reportUser(
            uid: widget.reportedUid,
            reason: _reason,
            note: _note.text,
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on FriendsException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = switch (error.failure) {
          FriendsFailure.invalidNote => l10n.reportNoteTooLong,
          FriendsFailure.offline => l10n.friendsErrorNetwork,
          _ => l10n.reportFailed,
        };
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = l10n.reportFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;

    return RDialog(
      title: l10n.reportTitle(widget.username),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final reason in ReportReason.values)
            Semantics(
              inMutuallyExclusiveGroup: true,
              checked: _reason == reason,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: _submitting
                    ? null
                    : () => setState(() => _reason = reason),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Icon(
                        _reason == reason
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        size: 19,
                        color: _reason == reason ? colors.teal : colors.muted,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _reasonLabel(l10n, reason),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.reportNoteLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: colors.muted,
                  ),
                ),
              ),
              Text(
                l10n.reportNoteCounter(_note.text.length),
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
          const SizedBox(height: 5),
          RTextField(
            hint: l10n.reportNoteHint,
            controller: _note,
            enabled: !_submitting,
            minLines: 3,
            maxLines: 3,
            onChanged: _onNoteChanged,
          ),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Text(
              _error!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: colors.danger,
              ),
            ),
          ],
        ],
      ),
      actions: [
        RButton(
          label: l10n.reportCancel,
          variant: RButtonVariant.secondary,
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
        ),
        RButton(
          label: l10n.reportSubmit,
          variant: RButtonVariant.danger,
          onPressed: _submitting ? null : _submit,
        ),
      ],
    );
  }
}

String _reasonLabel(AppLocalizations l10n, ReportReason reason) {
  return switch (reason) {
    ReportReason.offensiveUsername => l10n.reportReasonOffensive,
    ReportReason.cheating => l10n.reportReasonCheating,
    ReportReason.harassment => l10n.reportReasonHarassment,
    ReportReason.other => l10n.reportReasonOther,
  };
}
