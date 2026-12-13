import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:rattha/core/di/providers.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/theme/theme_controller.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/settings/presentation/settings_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

class BackupRestoreScreen extends ConsumerStatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  ConsumerState<BackupRestoreScreen> createState() =>
      _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends ConsumerState<BackupRestoreScreen> {
  bool _busy = false;

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final contents = await ref.read(exportBackupProvider)(
        exportedAt: DateTime.now(),
      );
      final directory = await getTemporaryDirectory();
      final filename =
          'rattha_backup_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.json';
      final file = File(p.join(directory.path, filename));
      await file.writeAsString(contents, encoding: utf8, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: filename,
          fileNameOverrides: [filename],
        ),
      );
      if (mounted) _message(AppLocalizations.of(context).backupExported);
    } catch (_) {
      if (mounted) {
        _message(AppLocalizations.of(context).backupExportFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final l10n = AppLocalizations.of(context);
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (picked == null || !mounted) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.backupConfirmTitle),
        content: Text(l10n.backupConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.backupCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.backupRestoreAction),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final contents = utf8.decode(bytes);
      await ref.read(restoreBackupProvider)(contents);
      final settings = await ref
          .read(settingsPreferencesRepositoryProvider)
          .readSnapshot();
      await ref
          .read(themeControllerProvider.notifier)
          .setMode(AppThemeMode.values.byName(settings.appearance));
      await ref.read(reminderServiceProvider).reschedule(settings);
      if (mounted) _message(l10n.backupRestored);
    } on FormatException {
      if (mounted) _message(l10n.backupInvalid);
    } catch (_) {
      if (mounted) _message(l10n.backupRestoreFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.screen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            RTopBar(title: l10n.backupTitle, onBack: () => context.pop()),
            RCard(
              margin: const EdgeInsetsDirectional.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.backupExportTitle,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.backupExportDescription,
                    style: TextStyle(color: context.colors.muted),
                  ),
                  const SizedBox(height: 12),
                  RButton(
                    label: l10n.backupExportButton,
                    icon: Icons.ios_share,
                    onPressed: _busy ? null : _export,
                  ),
                ],
              ),
            ),
            RCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.backupImportTitle,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.backupImportDescription,
                    style: TextStyle(color: context.colors.muted),
                  ),
                  const SizedBox(height: 12),
                  RButton(
                    label: l10n.backupChooseFile,
                    variant: RButtonVariant.secondary,
                    icon: Icons.file_open_outlined,
                    onPressed: _busy ? null : _import,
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
