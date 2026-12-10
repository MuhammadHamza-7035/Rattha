import 'package:material_ui/material_ui.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Temporary Profile tab body. Replaced in P11.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Text(
            AppLocalizations.of(context).tabProfile,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
      ),
    );
  }
}
