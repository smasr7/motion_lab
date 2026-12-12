import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:motion_lab/demos/implicit_demo.dart';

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
}
