import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/importer/importer_providers.dart';
import 'package:rattha/features/importer/presentation/import_session_notifier.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 09 — paste Markdown or pick a `.md` file.
class ImportInputScreen extends ConsumerStatefulWidget {
  const ImportInputScreen({super.key});

  @override
  ConsumerState<ImportInputScreen> createState() => _ImportInputScreenState();
}

class _ImportInputScreenState extends ConsumerState<ImportInputScreen> {
  late final TextEditingController _controller = TextEditingController(
    text: ref.read(importSessionNotifierProvider).rawText,
  );
  bool _isPicking = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutePaths.importStart);
    }
  }

  Future<void> _copyPrompt() async {
    final l10n = AppLocalizations.of(context);
    final prompt = ref.read(buildCopyPromptProvider)();
    await Clipboard.setData(ClipboardData(text: prompt));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.importPromptCopied)));
  }

  Future<void> _paste() async {
    final l10n = AppLocalizations.of(context);
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = data?.text;
    if (text == null || text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.importClipboardEmpty)));
      return;
    }
    _controller.text = text;
    await ref.read(importSessionNotifierProvider.notifier).setText(text);
  }

  Future<void> _pickFile() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _isPicking = true);
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['md', 'markdown', 'txt'],
      );
      if (!mounted || file == null) return;
      final bytes = await file.readAsBytes();
      await ref.read(importSessionNotifierProvider.notifier).pickFile(bytes);
      if (!mounted) return;
      _controller.text = ref.read(importSessionNotifierProvider).rawText;
      _openPreviewIfReady();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.importFileReadError)));
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  Future<void> _preview() async {
    final l10n = AppLocalizations.of(context);
    final text = _controller.text;
    if (text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.importNothingToImport)));
      return;
    }
    await ref.read(importSessionNotifierProvider.notifier).setText(text);
    if (!mounted) return;
    _openPreviewIfReady();
  }

  void _openPreviewIfReady() {
    final state = ref.read(importSessionNotifierProvider);
    if (state.preview != null) {
      context.push(AppRoutePaths.importPreview);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final error = ref.watch(importSessionNotifierProvider).error;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 14),
          child: Column(
            children: [
              RTopBar(
                title: l10n.importPasteTitle,
                onBack: _back,
                actions: [
                  RButton(
                    label: l10n.importPaste,
                    variant: RButtonVariant.tonal,
                    icon: Icons.content_paste,
                    expand: false,
                    onPressed: _paste,
                  ),
                ],
              ),
              Expanded(
                child: ListView(
                  children: [
                    RCard(
                      variant: RCardVariant.tonal,
                      margin: const EdgeInsetsDirectional.only(bottom: 10),
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        12,
                        8,
                        8,
                        8,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.importPasteHintTitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: colors.tealInk,
                                  ),
                                ),
                                Text(
                                  l10n.importPasteHintBody,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: colors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          RButton(
                            label: l10n.importCopyPrompt,
                            variant: RButtonVariant.text,
                            expand: false,
                            onPressed: _copyPrompt,
                          ),
                        ],
                      ),
                    ),
                    RTextField(
                      controller: _controller,
                      hint: l10n.importMarkdownHint,
                      minLines: 8,
                      maxLines: 12,
                      errorText: error,
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        vertical: 8,
                      ),
                      child: Text(
                        l10n.importOr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: colors.muted,
                        ),
                      ),
                    ),
                    _PickFileCard(
                      busy: _isPicking,
                      title: l10n.importPickFile,
                      body: l10n.importPickFileBody,
                      onTap: _isPicking ? null : _pickFile,
                    ),
                  ],
                ),
              ),
              RButton(label: l10n.importPreviewAction, onPressed: _preview),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickFileCard extends StatelessWidget {
  const _PickFileCard({
    required this.busy,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final bool busy;
  final String title;
  final String body;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: title,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(context.ratt.radius),
          onTap: onTap,
          child: RCard(
            variant: RCardVariant.tonal,
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            child: Column(
              children: [
                Icon(
                  busy ? Icons.hourglass_top : Icons.description_outlined,
                  size: 22,
                  color: colors.tealInk,
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: colors.tealInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
