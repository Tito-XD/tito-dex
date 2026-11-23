import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:titodex/theme/motion_preferences.dart';
import 'package:titodex/widgets/tito_animated_number.dart';
import 'package:titodex/widgets/tito_rolling_summary.dart';

Widget _app(String text) => MaterialApp(
  home: Scaffold(
    body: DefaultTextStyle(
      style: const TextStyle(fontSize: 14),
      child: TitoRollingSummary(text, identity: 'session'),
    ),
  ),
);

List<String> _numbers(WidgetTester tester) => [
  for (final element in find.byType(TitoAnimatedNumber).evaluate())
    (element as StatefulElement).state is TitoAnimatedNumberState
        ? (element.state as TitoAnimatedNumberState).displayedText
        : '',
];

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    TitoAnimatedNumberState.debugResetMemory();
    await motionPreferences.setListAnimationsEnabled(true);
  });

  testWidgets('numbers roll in place while the words stay put', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(_app('13–16 HP · 18.6–22.1%'));
      expect(_numbers(tester), ['13', '16', '18.6', '22.1']);
      expect(find.bySemanticsLabel('13–16 HP · 18.6–22.1%'), findsOneWidget);

      await tester.pumpWidget(_app('20–24 HP · 28.0–33.6%'));
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.hasRunningAnimations, isTrue);
      final mid = _numbers(tester);
      expect(int.parse(mid[0]), inExclusiveRange(13, 20));
      expect(double.parse(mid[2]), inExclusiveRange(18.6, 28.0));
      expect(find.bySemanticsLabel('20–24 HP · 28.0–33.6%'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(_numbers(tester), ['20', '24', '28.0', '33.6']);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('new wording shows its numbers at once', (tester) async {
    await tester.pumpWidget(_app('攻击 · 120'));
    await tester.pumpWidget(_app('速度 · 95'));
    expect(tester.hasRunningAnimations, isFalse);
    expect(_numbers(tester), ['95']);
    await tester.pumpWidget(_app('速度 · 140'));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(_numbers(tester), ['140']);
  });

  testWidgets('text without numbers stays plain', (tester) async {
    await tester.pumpWidget(_app('伤害估算'));
    expect(find.byType(TitoAnimatedNumber), findsNothing);
    expect(find.text('伤害估算'), findsOneWidget);
  });
}
