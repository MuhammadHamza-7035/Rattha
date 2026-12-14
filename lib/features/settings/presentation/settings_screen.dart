import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rattha/core/di/providers.dart';
import 'package:rattha/core/router/routes.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/theme/theme_controller.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/settings/domain/settings_repository.dart';
import 'package:rattha/features/settings/presentation/settings_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

const supportEmailAddress = 'support@example.com';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  SettingsSnapshot? _settings;
  String _version = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final settings = await ref
        .read(settingsPreferencesRepositoryProvider)
        .readSnapshot();
    final package = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _version = package.version;
    });
  }

  Future<void> _save(SettingsSnapshot settings) async {
    final previous = _settings;
    setState(() {
      _saving = true;
      _settings = settings;
    });
    try {
      await ref
          .read(settingsPreferencesRepositoryProvider)
          .writeSnapshot(settings);
      final mode = AppThemeMode.values.byName(settings.appearance);
      await ref.read(themeControllerProvider.notifier).setMode(mode);
      if (previous == null ||
          previous.remindersEnabled != settings.remindersEnabled ||
          previous.reminderTime != settings.reminderTime) {
        await ref.read(reminderServiceProvider).reschedule(settings);
      }
    } catch (_) {
      if (mounted) {
        _settings = await ref
            .read(settingsPreferencesRepositoryProvider)
            .readSnapshot();
        if (mounted) {
          setState(() {});
          _showMessage(AppLocalizations.of(context).settingsSaveFailed);
        }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editDailyGoal(SettingsSnapshot settings) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: '${settings.dailyGoal}');
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsDailyGoalTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l10n.settingsDailyGoalHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.settingsCancel),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(context, int.tryParse(controller.text.trim())),
            child: Text(l10n.settingsSave),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null && value > 0) {
      await _save(settings.copyWith(dailyGoal: value.clamp(1, 1000)));
    }
  }

  Future<void> _editLearningSteps(SettingsSnapshot settings) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(
      text: settings.learningSteps.map((step) => step.inMinutes).join(', '),
    );
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsLearningStepsTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l10n.settingsLearningStepsHint,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.settingsCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(l10n.settingsSave),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null) return;
    final minutes = value
        .split(',')
        .map((part) => int.tryParse(part.trim()))
        .toList();
    if (minutes.isEmpty ||
        minutes.any((step) => step == null || step < 1 || step > 720)) {
      if (mounted) _showMessage(l10n.settingsLearningStepsHint);
      return;
    }
    await _save(
      settings.copyWith(
        learningSteps: [for (final step in minutes) Duration(minutes: step!)],
      ),
    );
  }

  Future<void> _chooseReminderTime(SettingsSnapshot settings) async {
    final parts = settings.reminderTime.split(':');
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(parts.first),
        minute: int.parse(parts.last),
      ),
    );
    if (selected == null) return;
    final time =
        '${selected.hour.toString().padLeft(2, '0')}:${selected.minute.toString().padLeft(2, '0')}';
    await _save(settings.copyWith(reminderTime: time));
  }

  Future<void> _contactSupport() async {
    final uri = Uri(scheme: 'mailto', path: supportEmailAddress);
    if (!await launchUrl(uri) && mounted) {
      _showMessage(AppLocalizations.of(context).settingsContactSupport);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = _settings;
    return Scaffold(
      backgroundColor: context.colors.screen,
      body: SafeArea(
        child: settings == null
            ? const Center(child: CircularProgressIndicator())
            : IgnorePointer(
                ignoring: _saving,
                child: ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
                  children: [
                    RTopBar(
                      title: l10n.settingsTitle,
                      onBack: () => context.pop(),
                    ),
                    _sectionTitle(context, l10n.settingsStudySection),
                    RCard(
                      padding: EdgeInsetsDirectional.zero,
                      child: Column(
                        children: [
                          _SettingsRow(
                            title: l10n.settingsDailyGoal,
                            trailing: l10n.settingsDailyGoalValue(
                              settings.dailyGoal,
                            ),
                            onTap: () => _editDailyGoal(settings),
                          ),
                          _SettingsRow(
                            title: l10n.settingsLearningSteps,
                            trailing: settings.learningSteps
                                .map(
                                  (step) =>
                                      l10n.settingsMinutes(step.inMinutes),
                                )
                                .join(', '),
                            onTap: () => _editLearningSteps(settings),
                          ),
                          _SettingsSwitchRow(
                            title: l10n.settingsSound,
                            value: settings.soundEnabled,
                            onChanged: (value) =>
                                _save(settings.copyWith(soundEnabled: value)),
                          ),
                          _SettingsSwitchRow(
                            title: l10n.settingsHaptics,
                            value: settings.hapticsEnabled,
                            onChanged: (value) =>
                                _save(settings.copyWith(hapticsEnabled: value)),
                            last: true,
                          ),
                        ],
                      ),
                    ),
                    _sectionTitle(context, l10n.settingsReminders),
                    RCard(
                      padding: EdgeInsetsDirectional.zero,
                      child: Column(
                        children: [
                          _SettingsSwitchRow(
                            title: l10n.settingsDailyNudge,
                            value: settings.remindersEnabled,
                            onChanged: (value) => _save(
                              settings.copyWith(remindersEnabled: value),
                            ),
                          ),
                          _SettingsRow(
                            title: l10n.settingsReminderTime,
                            trailing: _displayTime(settings.reminderTime),
                            onTap: () => _chooseReminderTime(settings),
                            last: true,
                          ),
                        ],
                      ),
                    ),
                    _sectionTitle(context, l10n.settingsAppearance),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final (mode, label) in [
                          (AppThemeMode.system, l10n.themeSystem),
                          (AppThemeMode.paper, l10n.themePaper),
                          (AppThemeMode.slate, l10n.themeSlate),
                          (AppThemeMode.sepia, l10n.themeSepia),
                        ])
                          ChoiceChip(
                            label: Text(label),
                            selected: settings.appearance == mode.name,
                            onSelected: _saving
                                ? null
                                : (_) => _save(
                                    settings.copyWith(appearance: mode.name),
                                  ),
                          ),
                      ],
                    ),
                    _sectionTitle(context, l10n.settingsSupportLegal),
                    RCard(
                      padding: EdgeInsetsDirectional.zero,
                      child: Column(
                        children: [
                          _SettingsRow(
                            title: l10n.settingsAccount,
                            trailing: '›',
                            onTap: () =>
                                context.pushNamed(AppRouteNames.account),
                          ),
                          _SettingsRow(
                            title: l10n.settingsBlockedUsers,
                            trailing: '›',
                            onTap: () =>
                                context.pushNamed(AppRouteNames.blockedUsers),
                          ),
                          _SettingsRow(
                            title: l10n.settingsBackupRestore,
                            trailing: '›',
                            onTap: () =>
                                context.pushNamed(AppRouteNames.backupRestore),
                          ),
                          _SettingsRow(
                            title: l10n.settingsPrivacyPolicy,
                            trailing: '›',
                            onTap: () => context.pushNamed(
                              AppRouteNames.legalText,
                              pathParameters: {'document': 'privacy'},
                            ),
                          ),
                          _SettingsRow(
                            title: l10n.settingsTerms,
                            trailing: '›',
                            onTap: () => context.pushNamed(
                              AppRouteNames.legalText,
                              pathParameters: {'document': 'terms'},
                            ),
                          ),
                          _SettingsRow(
                            title: l10n.settingsContactSupport,
                            trailing: '›',
                            onTap: _contactSupport,
                          ),
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              14,
                              10,
                              14,
                              12,
                            ),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                l10n.settingsVersion(_version),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: context.colors.muted),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(2, 16, 2, 7),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: context.colors.muted, fontWeight: FontWeight.w900),
    ),
  );

  String _displayTime(String value) {
    final parts = value.split(':');
    final time = TimeOfDay(
      hour: int.parse(parts.first),
      minute: int.parse(parts.last),
    );
    return time.format(context);
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.title,
    required this.trailing,
    required this.onTap,
    this.last = false,
  });

  final String title;
  final String trailing;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
          child: Row(
            children: [
              Expanded(child: Text(title)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  trailing,
                  textAlign: TextAlign.end,
                  style: TextStyle(color: context.colors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
      if (!last)
        Divider(
          height: 1,
          indent: 14,
          endIndent: 14,
          color: context.colors.line,
        ),
    ],
  );
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.last = false,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool last;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsetsDirectional.only(start: 14, end: 6),
        child: Row(
          children: [
            Expanded(child: Text(title)),
            Switch.adaptive(value: value, onChanged: onChanged),
          ],
        ),
      ),
      if (!last)
        Divider(
          height: 1,
          indent: 14,
          endIndent: 14,
          color: context.colors.line,
        ),
    ],
  );
}

class LegalTextScreen extends StatelessWidget {
  const LegalTextScreen({super.key, required this.document});

  final String document;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = document == 'terms'
        ? l10n.settingsTerms
        : l10n.settingsPrivacyPolicy;
    return Scaffold(
      backgroundColor: context.colors.screen,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RTopBar(title: title, onBack: () => context.pop()),
              RCard(child: Text(l10n.settingsLegalPlaceholder)),
            ],
          ),
        ),
      ),
    );
  }
}
