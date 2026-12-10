import 'package:material_ui/material_ui.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Temporary Leaderboard tab body. Replaced in P14.
class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Text(
            AppLocalizations.of(context).tabLeaderboard,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
      ),
    );
  }
}
