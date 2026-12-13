import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_avatar.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_pill.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/features/auth/presentation/auth_error_text.dart';
import 'package:rattha/features/auth/presentation/auth_flow.dart';
import 'package:rattha/features/auth/presentation/auth_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 05 — unique username, 12 built-in avatars, then Home.
class CreateProfileScreen extends ConsumerStatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  ConsumerState<CreateProfileScreen> createState() =>
      _CreateProfileScreenState();
}

class _CreateProfileScreenState extends ConsumerState<CreateProfileScreen> {
  final _username = TextEditingController();

  @override
  void initState() {
    super.initState();
    ref.read(createProfileProvider.notifier).reset();
  }

  @override
  void dispose() {
    _username.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await ref.read(createProfileProvider.notifier).save();
    if (!mounted || !saved) return;
    await finishProfileCreation(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final state = ref.watch(createProfileProvider);

    final (errorText, helperText) = switch (state.availability) {
      UsernameAvailability.empty => (null, null),
      UsernameAvailability.checking => (
        null,
        l10n.createProfileUsernameChecking,
      ),
      UsernameAvailability.available => (
        null,
        l10n.createProfileUsernameAvailable,
      ),
      UsernameAvailability.taken => (l10n.createProfileUsernameTaken, null),
      UsernameAvailability.unverified => (l10n.authErrorNetwork, null),
      UsernameAvailability.invalid || UsernameAvailability.profane => (
        state.usernameError == null
            ? l10n.authErrorInvalidUsername
            : usernameErrorText(l10n, state.usernameError!),
        null,
      ),
    };

    return Scaffold(
      backgroundColor: colors.screen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 24),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: RPill(label: l10n.createProfileStep, kind: RPillKind.due),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.createProfileTitle,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.8,
                color: colors.ink,
              ),
            ),
            const SizedBox(height: 14),
            RCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RTextField(
                    label: l10n.createProfileUsername,
                    hint: 'moeen_dev',
                    controller: _username,
                    textInputAction: TextInputAction.done,
                    enabled: !state.submitting,
                    errorText: errorText,
                    helperText: helperText,
                    onChanged: (value) => ref
                        .read(createProfileProvider.notifier)
                        .setUsername(value),
                  ),
                  if (state.availability == UsernameAvailability.available) ...[
                    const SizedBox(height: 8),
                    RPill(
                      label: l10n.createProfileUsernameAvailable,
                      kind: RPillKind.good,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.createProfileAvatarHeading,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
                color: colors.muted,
              ),
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                for (final avatarId in rAvatarIds)
                  Center(
                    child: RAvatar(
                      avatarId: avatarId,
                      size: 52,
                      selected: state.avatarId == avatarId,
                      onTap: state.submitting
                          ? null
                          : () => ref
                                .read(createProfileProvider.notifier)
                                .setAvatar(avatarId),
                    ),
                  ),
              ],
            ),
            if (state.failure != null) ...[
              const SizedBox(height: 8),
              Text(
                authFailureText(l10n, state.failure!),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: colors.danger,
                ),
              ),
            ],
            const SizedBox(height: 14),
            RButton(
              label: l10n.createProfileSave,
              onPressed: state.canSubmit ? _save : null,
            ),
          ],
        ),
      ),
    );
  }
}
