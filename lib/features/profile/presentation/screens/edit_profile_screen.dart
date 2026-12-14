import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';
import 'package:rattha/core/widgets/r_avatar.dart';
import 'package:rattha/core/widgets/r_button.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_text_field.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/auth/domain/auth_validators.dart';
import 'package:rattha/features/profile/domain/public_profile.dart';
import 'package:rattha/features/profile/presentation/profile_providers.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Screen 24 — rename once every 30 days and pick one of the 12 avatars.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _username = TextEditingController();
  String _avatarId = 'owl';
  String? _usernameError;
  String? _failure;
  bool _saving = false;
  bool _initialized = false;

  @override
  void dispose() {
    _username.dispose();
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final profile = ref.read(currentProfileProvider).value;
    if (profile == null || _saving) return;

    final normalized = normalizeUsername(_username.text);
    setState(() {
      _saving = true;
      _failure = null;
      _usernameError = null;
    });

    try {
      if (normalized != profile.username) {
        final filter = await ref.read(profanityFilterProvider.future);
        final error = validateUsername(normalized, filter: filter);
        if (error != null) {
          if (!mounted) return;
          setState(() {
            _saving = false;
            _usernameError = switch (error) {
              UsernameError.profane => l10n.editProfileUsernameProfane,
              _ => l10n.editProfileUsernameInvalid,
            };
          });
          return;
        }

        final repository = ref.read(publicProfileRepositoryProvider);
        final available = await repository.isUsernameAvailable(
          normalized,
          currentUid: profile.uid,
        );
        if (!available) {
          if (!mounted) return;
          setState(() {
            _saving = false;
            _usernameError = l10n.editProfileUsernameTaken;
          });
          return;
        }

        await repository.saveProfile(
          uid: profile.uid,
          newUsername: normalized,
          avatarId: _avatarId,
        );
      } else if (_avatarId != profile.avatarId) {
        await ref
            .read(publicProfileRepositoryProvider)
            .saveProfile(
              uid: profile.uid,
              newUsername: profile.username,
              avatarId: _avatarId,
            );
      }

      if (!mounted) return;
      _message(l10n.editProfileSaved);
      context.pop();
    } on PublicProfileException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failure = switch (error.failure) {
          PublicProfileFailure.usernameTaken => l10n.editProfileUsernameTaken,
          PublicProfileFailure.cooldown => l10n.editProfileCooldownDays(
            error.daysRemaining,
          ),
          PublicProfileFailure.invalidUsername =>
            l10n.editProfileUsernameInvalid,
          PublicProfileFailure.offline => l10n.friendsErrorNetwork,
          _ => l10n.editProfileFailed,
        };
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failure = l10n.editProfileFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final profileAsync = ref.watch(currentProfileProvider);
    final profile = profileAsync.value;

    if (profile != null && !_initialized) {
      _username.text = profile.username;
      _avatarId = profile.avatarId;
      _initialized = true;
    }

    final window = profile == null
        ? null
        : usernameChangeWindow(
            lastChangedAt: profile.usernameChangedAt,
            now: DateTime.now(),
          );
    final canRename = window?.canChange ?? false;

    return Scaffold(
      backgroundColor: colors.screen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            RTopBar(title: l10n.editProfileTitle, onBack: () => context.pop()),
            if (profile == null)
              RCard(
                child: Row(
                  children: [
                    Icon(Icons.person_outline, color: colors.muted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        profileAsync.isLoading
                            ? l10n.editProfileLoading
                            : l10n.editProfileGuest,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: colors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              RCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RTextField(
                      label: l10n.editProfileUsername,
                      hint: 'moeen_dev',
                      controller: _username,
                      enabled: canRename && !_saving,
                      textInputAction: TextInputAction.done,
                      errorText: _usernameError,
                      helperText: canRename
                          ? l10n.editProfileCooldownNote
                          : l10n.editProfileCooldownDays(
                              window?.daysRemaining ?? 0,
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.editProfileAvatarHeading,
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
                        selected: _avatarId == avatarId,
                        onTap: _saving
                            ? null
                            : () => setState(() => _avatarId = avatarId),
                      ),
                    ),
                ],
              ),
              if (_failure != null) ...[
                const SizedBox(height: 8),
                Text(
                  _failure!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: colors.danger,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              RButton(
                label: l10n.editProfileSave,
                onPressed: _saving ? null : _save,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
