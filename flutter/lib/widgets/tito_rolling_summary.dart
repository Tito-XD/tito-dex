import 'package:flutter/material.dart';

import 'tito_animated_number.dart';

/// One line of text whose numbers roll like [TitoAnimatedNumber] while the
/// words around them stay still: `攻击 · 120`, `13–16 HP · 18.6–22.1%`.
///
/// Each number keeps its slot by position (the first number, the second…)
/// under [identity], so a changed reading rolls on from what was shown. When
/// the words themselves change (another stat, another tool) every number is
/// a new slot and simply appears. Assistive technology reads [text].
class TitoRollingSummary extends StatelessWidget {
  const TitoRollingSummary(this.text, {super.key, required this.identity});

  final String text;
  final Object identity;

  static final _number = RegExp(r'\d+(?:\.\d+)?');

  @override
  Widget build(BuildContext context) {
    final matches = _number.allMatches(text).toList();
    if (matches.isEmpty) return Text(text);
    // Numbers only roll among summaries with the same wording.
    final shape = text.replaceAll(_number, '#');
    final spans = <InlineSpan>[];
    var cursor = 0;
    for (var i = 0; i < matches.length; i++) {
      final match = matches[i];
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      final digits = match.group(0)!;
      final dot = digits.indexOf('.');
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: TitoAnimatedNumber(
            value: num.parse(digits),
            fractionDigits: dot < 0 ? 0 : digits.length - dot - 1,
            identity: (identity, shape, i),
            style: DefaultTextStyle.of(context).style,
          ),
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Text.rich(TextSpan(children: spans)),
    );
  }
}
