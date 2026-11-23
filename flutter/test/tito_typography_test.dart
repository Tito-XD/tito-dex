import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:titodex/theme/tito_typography.dart';

void main() {
  test('TitoTypography sets Allo with Nunito and CJK fallbacks', () {
    final style = TitoTypography.style(
      fontSize: 14,
      fontWeight: FontWeight.w700,
    );

    expect(style.fontFamily, TitoTypography.fontFamily);
    expect(style.fontFamily, 'Allo');
    expect(style.fontFamilyFallback!.take(2), ['Nunito', 'Noto Sans CJK SC']);
    expect(style.decoration, TextDecoration.none);
  });

  test('numeric styles use tabular figures and a slashed zero', () {
    final style = TitoTypography.numeric(const TextStyle(fontSize: 20));
    expect(
      style.fontFeatures,
      containsAll(const [
        FontFeature.tabularFigures(),
        FontFeature.slashedZero(),
      ]),
    );
  });
}
