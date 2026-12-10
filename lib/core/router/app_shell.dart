import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/widgets/r_bottom_nav.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Floating pill navigation shown on the three tab roots.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
          child: RBottomNav(
            currentIndex: navigationShell.currentIndex,
            items: [
              RBottomNavItem(icon: Icons.style_outlined, label: l10n.tabHome),
              RBottomNavItem(
                icon: Icons.emoji_events_outlined,
                label: l10n.tabLeaderboard,
              ),
              RBottomNavItem(
                icon: Icons.person_outline,
                label: l10n.tabProfile,
              ),
            ],
            onTap: (index) => navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            ),
          ),
        ),
      ),
    );
  }
}
