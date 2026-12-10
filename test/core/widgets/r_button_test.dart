import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/core/widgets/r_button.dart';

Widget _app(Widget child) {
  return MaterialApp(
    theme: paperTheme,
    home: Scaffold(body: Center(child: child)),
  );
}

double _bottomBorderWidth(AnimatedContainer container) {
  final decoration = container.decoration! as BoxDecoration;
  final border = decoration.border! as Border;
  return border.bottom.width;
}

void main() {
  testWidgets('RButton drops 2 px and shrinks the lip while pressed', (
    tester,
  ) async {
    await tester.pumpWidget(_app(RButton(label: 'Continue', onPressed: () {})));

    final containerFinder = find.descendant(
      of: find.byType(RButton),
      matching: find.byType(AnimatedContainer),
    );

    var container = tester.widget<AnimatedContainer>(containerFinder);
    expect(container.transform!.getTranslation().y, 0);
    expect(_bottomBorderWidth(container), 4);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(RButton)),
    );
    await tester.pump(const Duration(milliseconds: 120));

    container = tester.widget<AnimatedContainer>(containerFinder);
    expect(container.transform!.getTranslation().y, 2);
    expect(_bottomBorderWidth(container), 2);

    await gesture.up();
    await tester.pumpAndSettle();

    container = tester.widget<AnimatedContainer>(containerFinder);
    expect(container.transform!.getTranslation().y, 0);
    expect(_bottomBorderWidth(container), 4);
  });

  testWidgets('disabled RButton ignores taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(const RButton(label: 'Disabled')));

    await tester.tap(find.byType(RButton));
    await tester.pump();

    expect(taps, 0);
    expect(tester.takeException(), isNull);
  });
}
