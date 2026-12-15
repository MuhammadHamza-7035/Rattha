import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/core/widgets/r_avatar.dart';
import 'package:rattha/core/widgets/r_card.dart';
import 'package:rattha/core/widgets/r_chip.dart';
import 'package:rattha/core/widgets/r_progress_bar.dart';
import 'package:rattha/core/widgets/r_segmented.dart';
import 'package:rattha/core/widgets/r_switch.dart';

void main() {
  testWidgets('shared card and progress widgets render accessible content', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: paperTheme,
        home: const Scaffold(
          body: Column(
            children: [
              RCard(child: Text('Card content')),
              RProgressBar(value: 0.5, semanticLabel: 'Study progress'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Card content'), findsOneWidget);
    expect(find.bySemanticsLabel('Study progress'), findsOneWidget);
    expect(find.byType(RCard), findsOneWidget);
  });

  testWidgets('chip, switch, and avatar expose labels and respond to taps', (
    tester,
  ) async {
    var chipSelected = false;
    var switchValue = false;
    var avatarSelected = false;
    var selectedSegment = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: paperTheme,
        home: Scaffold(
          body: Column(
            children: [
              RChip(
                label: 'Selected deck',
                onSelected: (value) => chipSelected = value,
              ),
              RSwitch(
                value: false,
                semanticLabel: 'Daily reminder',
                onChanged: (value) => switchValue = value,
              ),
              RSegmented(
                segments: ['Paper', 'Slate'],
                selectedIndex: 0,
                onChanged: (index) => selectedSegment = index,
              ),
              RAvatar(
                avatarId: 'owl',
                size: 40,
                semanticLabel: 'Owl avatar',
                onTap: () => avatarSelected = true,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Selected deck',
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Daily reminder',
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Owl avatar',
      ),
      findsWidgets,
    );
    expect(tester.getSize(find.byType(RChip)).height, greaterThanOrEqualTo(48));
    expect(
      tester.getSize(find.byType(RSwitch)).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.byType(RSegmented)).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.byType(RAvatar)).width,
      greaterThanOrEqualTo(48),
    );

    final chipRect = tester.getRect(find.byType(RChip));
    await tester.tapAt(Offset(chipRect.center.dx, chipRect.top + 1));
    await tester.tap(find.byType(RSwitch));
    await tester.tap(find.text('Slate'));
    await tester.tap(find.byType(RAvatar));
    expect(chipSelected, isTrue);
    expect(switchValue, isTrue);
    expect(selectedSegment, 1);
    expect(avatarSelected, isTrue);
  });
}
