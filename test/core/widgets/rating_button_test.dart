import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_colors.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/core/widgets/rating_button.dart';

Widget _app(ThemeData theme) {
  const ratings = [Rating.again, Rating.hard, Rating.good, Rating.easy];
  const labels = ['Again', 'Hard', 'Good', 'Easy'];

  return MaterialApp(
    theme: theme,
    darkTheme: theme,
    themeMode: ThemeMode.light,
    home: Scaffold(
      body: Row(
        children: [
          for (var index = 0; index < ratings.length; index++)
            Expanded(
              child: RatingButton(
                rating: ratings[index],
                label: labels[index],
                timeLabel: '10m',
                onPressed: () {},
              ),
            ),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('RatingButton uses the fixed answer tokens in every theme', (
    tester,
  ) async {
    final themes = <ThemeData>[paperTheme, slateTheme, sepiaTheme];
    final palettes = <AppColors>[paperColors, slateColors, sepiaColors];

    for (var themeIndex = 0; themeIndex < themes.length; themeIndex++) {
      await tester.pumpWidget(_app(themes[themeIndex]));
      await tester.pump();

      final buttons = find.byType(RatingButton);
      expect(buttons, findsNWidgets(4));

      for (var index = 0; index < 4; index++) {
        final container = tester.widget<AnimatedContainer>(
          find.descendant(
            of: buttons.at(index),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final decoration = container.decoration! as BoxDecoration;
        final border = decoration.border! as Border;

        final palette = palettes[themeIndex];
        final expected = switch (index) {
          0 => palette.ansAgain,
          1 => palette.ansHard,
          2 => palette.ansGood,
          _ => palette.ansEasy,
        };
        final expectedLip = switch (index) {
          0 => palette.ansAgainLip,
          1 => palette.ansHardLip,
          2 => palette.ansGoodLip,
          _ => palette.ansEasyLip,
        };

        expect(decoration.color, expected);
        expect(border.bottom.color, expectedLip);
      }

      // The fixed answer colours never change between palettes.
      expect(palettes.first.ansAgain, palettes.last.ansAgain);
      expect(palettes.first.ansEasy, palettes.last.ansEasy);
      expect(tester.takeException(), isNull);
    }
  });
}
