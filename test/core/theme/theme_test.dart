import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_colors.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

Widget _app(ThemeData theme, Widget child) {
  return MaterialApp(
    theme: theme,
    darkTheme: theme,
    themeMode: ThemeMode.light,
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('paper, slate and sepia themes build with Rattha tokens', (
    tester,
  ) async {
    final themes = <ThemeData>[paperTheme, slateTheme, sepiaTheme];
    final palettes = <AppColors>[paperColors, slateColors, sepiaColors];

    for (var index = 0; index < themes.length; index++) {
      await tester.pumpWidget(_app(themes[index], const Text('Hello')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final context = tester.element(find.text('Hello'));
      final tokens = Theme.of(context).extension<RattTokens>();

      expect(tokens, isNotNull);
      expect(context.colors.screen, palettes[index].screen);
      expect(context.colors.teal, palettes[index].teal);
      expect(Theme.of(context).useMaterial3, isTrue);
      expect(Theme.of(context).textTheme.bodyMedium!.fontFamily, 'Nunito');
      expect(
        Theme.of(context).textTheme.bodySmall!.fontSize,
        greaterThanOrEqualTo(12),
      );
    }
  });
}
