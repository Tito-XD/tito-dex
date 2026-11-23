import 'package:flutter/services.dart';

/// Loads the bundled Latin fonts the app actually renders with: Allo (the
/// primary family) and Nunito (its fallback). Layout tests measure real glyph
/// widths with these instead of the test font.
Future<void> loadBundledLatinFonts() async {
  await (FontLoader(
    'Allo',
  )..addFont(rootBundle.load('assets/fonts/AlloVariable.ttf'))).load();
  final nunito = FontLoader('Nunito');
  for (final weight in ['Regular', 'SemiBold', 'Bold', 'ExtraBold']) {
    nunito.addFont(rootBundle.load('assets/fonts/Nunito-$weight.ttf'));
  }
  await nunito.load();
}
