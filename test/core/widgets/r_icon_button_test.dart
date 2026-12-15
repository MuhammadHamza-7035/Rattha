import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/core/widgets/r_top_bar.dart';

void main() {
  testWidgets('icon button exposes a label and a 48 dp tap target', (
    tester,
  ) async {
    var pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: paperTheme,
        home: Scaffold(
          body: Center(
            child: RIconButton(
              icon: Icons.close,
              semanticLabel: 'Close',
              onPressed: () => pressed = true,
            ),
          ),
        ),
      ),
    );

    final button = find.byType(RIconButton);
    expect(find.bySemanticsLabel('Close'), findsOneWidget);
    expect(tester.getSize(button).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));

    final topLeft = tester.getTopLeft(button);
    await tester.tapAt(topLeft + const Offset(1, 1));
    expect(pressed, isTrue);
  });
}
