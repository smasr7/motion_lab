import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';

void main() {
  group('Part 2 · Implicit and tween', () {
    testWidgets('AnimatedContainer grows smoothly from 100 to 220',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

      expect(tester.getSize(find.byType(AnimatedContainer)).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final midWidth = tester.getSize(find.byType(AnimatedContainer)).width;
      expect(midWidth, greaterThan(100));
      expect(midWidth, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AnimatedContainer)).width, 220);
    });

    testWidgets('AnimatedOpacity FadeTransition reaches 1.0 after tap',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      final fade = tester.widget<FadeTransition>(
        find.descendant(
          of: find.byType(AnimatedOpacity),
          matching: find.byType(FadeTransition),
        ),
      );
      expect(fade.opacity.value, 1.0);
    });
  });

  group('Part 3 · Explicit and staggered', () {
    testWidgets('ExplicitDemo shows 50 % halfway through Forward',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));

      await tester.tap(find.text('Forward'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('50 %'), findsOneWidget);
    });

    testWidgets('StaggeredDemo container finishes at 200 wide', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(Container)).width, 200);
    });
  });

  group('Part 4 · Hero and list', () {
    testWidgets('AnimatedList adds Item 4 and removes it again',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Item 4'), findsOneWidget);

      final row = find.widgetWithText(ListTile, 'Item 4');
      await tester.tap(
        find.descendant(of: row, matching: find.byIcon(Icons.delete)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Item 4'), findsNothing);
    });

    testWidgets('Hero flight opens the detail page for box-0', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: HeroDemo()));

      await tester.tap(find.byType(Hero).first);
      await tester.pumpAndSettle();

      expect(find.text('box-0'), findsOneWidget);
    });
  });

  group('Part 5 · Custom', () {
    test('RingPainter only repaints when the sweep changes', () {
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
    });

    testWidgets('CustomDemo runs for a second and paints a wave',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: CustomDemo()));
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is WavePainter,
        ),
        findsOneWidget,
      );
    });
  });
}
