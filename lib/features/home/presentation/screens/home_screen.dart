import 'package:material_ui/material_ui.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Temporary Home tab body. Replaced by the real screen in P07.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Text(
            AppLocalizations.of(context).tabHome,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
      ),
    );
  }
}
