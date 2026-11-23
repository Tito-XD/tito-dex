import 'package:flutter/material.dart';

import 'app_visual_style.dart';
import 'device_layout.dart';
import 'tito_colors.dart';
import 'trainer_journal.dart';

/// TitoDex typography — Allo for Latin, system CJK for Chinese.
abstract final class TitoTypography {
  static const fontFamily = 'Allo';

  /// Allo figures for calculated values (damage, stats, multipliers): every
  /// digit the same width so rolling digits never shift, and a slashed zero
  /// so 0 never reads as O.
  static const numericFeatures = [
    FontFeature.tabularFigures(),
    FontFeature.slashedZero(),
  ];

  /// Adds [numericFeatures] to [style], keeping any features it already has.
  static TextStyle numeric(TextStyle style) => style.copyWith(
    fontFeatures: [...?style.fontFeatures, ...numericFeatures],
  );

  /// Theme-correct body ink: Journal gray-blue, Flat `onSurface`.
  static Color get inkColor => resolveColor(TitoColors.ink);

  /// Theme-correct secondary text / icon gray. Use instead of the fixed
  /// [TitoColors.mutedInk] so Flat UI never shows two different grays.
  static Color get mutedColor => resolveColor(TitoColors.mutedInk);

  /// Weight for styles built outside [style] (e.g. `copyWith`): Trainer's
  /// Journal maps each weight one step lighter.
  static FontWeight weight(FontWeight requested) =>
      TrainerJournal.weight(requested);

  /// Maps the two shared sticker inks onto the active theme's equivalents.
  static Color resolveColor(Color color) {
    if (appVisualStyle.usesTrainerJournal) {
      if (color == TitoColors.ink) return TrainerJournal.ink;
      if (color == TitoColors.mutedInk) return TrainerJournal.muted;
    } else if (appVisualStyle.usesFlatUi) {
      if (color == TitoColors.ink) return titoFlatColorScheme.onSurface;
      if (color == TitoColors.mutedInk) {
        return titoFlatColorScheme.onSurfaceVariant;
      }
    }
    return color;
  }

  static TextStyle style({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w600,
    Color color = TitoColors.ink,
    double? height,
    double? letterSpacing,
  }) {
    return _base(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle _base({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w600,
    Color color = TitoColors.ink,
    double? height,
    double? letterSpacing,
  }) {
    final resolvedColor = resolveColor(color);
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: const [
        'Nunito',
        'Noto Sans CJK SC',
        'Noto Sans SC',
        'sans-serif',
      ],
      fontSize: fontSize,
      fontWeight: TrainerJournal.weight(fontWeight),
      color: resolvedColor,
      height: height,
      letterSpacing: letterSpacing,
      decoration: TextDecoration.none,
      decorationThickness: 0,
    );
  }

  /// Preserves the intentionally larger Home/dashboard typography without a
  /// route-wide inherited scale that can leak into title bars and dialogs.
  static TextStyle homeStyle(BuildContext context, TextStyle style) {
    final size = style.fontSize;
    if (size == null ||
        (!DeviceLayout.isNativeTarget &&
            !DeviceLayout.useSquareDashboard(context))) {
      return style;
    }
    return style.copyWith(fontSize: size * DeviceLayout.handheldUiScale);
  }

  static double _sz(BuildContext context, double phone, double handheld) {
    final base =
        DeviceLayout.isNativeTarget || DeviceLayout.useSquareDashboard(context)
        ? handheld
        : phone;
    return base;
  }

  /// Large titles on the blue gradient shell (Dex, Search, etc.).
  static TextStyle pageTitleOnGradient(BuildContext context) => _base(
    fontSize: _sz(context, 22, 18),
    fontWeight: FontWeight.w800,
    color: TitoColors.card,
    letterSpacing: -0.3,
  );

  static TextStyle pageSubtitleOnGradient(BuildContext context) => _base(
    fontSize: _sz(context, 14, 11),
    fontWeight: FontWeight.w600,
    color: TitoColors.card,
    height: 1.35,
  );

  static TextStyle pageNoteOnGradient(BuildContext context) => _base(
    fontSize: _sz(context, 14, 12),
    fontWeight: FontWeight.w700,
    color: TitoColors.card,
  );

  /// Cream / sky / mint sticker card content.
  static TextStyle cardTitle(BuildContext context) =>
      _base(fontSize: _sz(context, 18, 13), fontWeight: FontWeight.w800);

  static TextStyle cardSectionTitle(BuildContext context) =>
      _base(fontSize: _sz(context, 16, 12), fontWeight: FontWeight.w900);

  static TextStyle cardBody(BuildContext context) => _base(
    fontSize: _sz(context, 14, 11),
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static TextStyle cardBodyStrong(BuildContext context) =>
      cardBody(context).copyWith(fontWeight: FontWeight.w700);

  static TextStyle cardBodyEmphasis(BuildContext context) =>
      cardBody(context).copyWith(fontWeight: FontWeight.w800);

  static TextStyle cardMuted(BuildContext context) => _base(
    fontSize: _sz(context, 12, 11),
    fontWeight: FontWeight.w600,
    color: TitoColors.mutedInk,
  );

  static TextStyle cardLabel(BuildContext context) => _base(
    fontSize: _sz(context, 14, 12),
    fontWeight: FontWeight.w600,
    color: TitoColors.mutedInk,
  );

  static TextStyle cardValue(BuildContext context) =>
      _base(fontSize: _sz(context, 14, 12), fontWeight: FontWeight.w800);

  static TextStyle cardValueLarge(BuildContext context) =>
      _base(fontSize: _sz(context, 18, 13), fontWeight: FontWeight.w900);

  /// Deep-blue sticker cards.
  static TextStyle onDeepTitle(BuildContext context) => _base(
    fontSize: _sz(context, 22, 18),
    fontWeight: FontWeight.w800,
    color: TitoColors.card,
    letterSpacing: -0.3,
  );

  static TextStyle onDeepSubtitle(BuildContext context) => _base(
    fontSize: _sz(context, 14, 12),
    fontWeight: FontWeight.w600,
    color: TitoColors.skyBlue,
  );

  static TextStyle onDeepMetaLabel(BuildContext context) => _base(
    fontSize: _sz(context, 12, 10),
    fontWeight: FontWeight.w700,
    color: TitoColors.skyBlue,
  );

  static TextStyle onDeepMetaValue(BuildContext context) => _base(
    fontSize: _sz(context, 14, 12),
    fontWeight: FontWeight.w800,
    color: TitoColors.card,
  );

  static TextStyle onDeepOverline(BuildContext context) => _base(
    fontSize: _sz(context, 12, 10),
    fontWeight: FontWeight.w700,
    color: TitoColors.skyBlue,
    letterSpacing: 0.8,
  );

  static TextStyle onDeepHeading(BuildContext context) => _base(
    fontSize: _sz(context, 20, 13),
    fontWeight: FontWeight.w800,
    color: TitoColors.card,
    letterSpacing: -0.3,
  );

  /// Small utility styles.
  static TextStyle overline(BuildContext context) => _base(
    fontSize: _sz(context, 11, 10),
    fontWeight: FontWeight.w700,
    color: TitoColors.mutedInk,
    letterSpacing: 0.8,
  );

  static TextStyle caption(BuildContext context) => _base(
    fontSize: _sz(context, 12, 10),
    fontWeight: FontWeight.w600,
    color: TitoColors.mutedInk,
  );

  static TextStyle captionStrong(BuildContext context) =>
      caption(context).copyWith(fontWeight: FontWeight.w800);

  static TextStyle chip(BuildContext context) =>
      _base(fontSize: _sz(context, 12, 11), fontWeight: FontWeight.w800);

  static TextStyle statusBadge(BuildContext context) =>
      _base(fontSize: _sz(context, 10, 9), fontWeight: FontWeight.w800);

  static TextStyle dexNumber(BuildContext context) => _base(
    fontSize: _sz(context, 11, 10),
    fontWeight: FontWeight.w700,
    color: TitoColors.mutedInk,
  );

  static TextStyle settingsTitle(BuildContext context) => _base(
    fontSize: _sz(context, 24, 20),
    fontWeight: FontWeight.w800,
    color: TitoColors.card,
  );

  static TextStyle accentCoral(BuildContext context) => _base(
    fontSize: _sz(context, 14, 12),
    fontWeight: FontWeight.w800,
    color: TitoColors.coral,
  );

  static TextStyle companionBubble(BuildContext context) =>
      _base(fontSize: _sz(context, 13, 12), fontWeight: FontWeight.w700);

  static TextStyle companionName(BuildContext context) => _base(
    fontSize: _sz(context, 12, 11),
    fontWeight: FontWeight.w800,
    color: TitoColors.card,
  );

  static TextStyle navLabel(BuildContext context, {required bool selected}) =>
      _base(
        fontSize: _sz(context, 10, 8),
        fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
        color: selected ? TitoColors.deepBlue : TitoColors.skyBlue,
      );

  static TextStyle quickTileLabel(BuildContext context) => _base(
    fontSize: _sz(context, 13, 10),
    fontWeight: FontWeight.w800,
    color: TitoColors.deepBlue,
  );

  /// Secondary error detail inside cream cards (not raw exception dumps).
  static TextStyle errorDetail(BuildContext context) => _base(
    fontSize: _sz(context, 13, 11),
    fontWeight: FontWeight.w600,
    color: TitoColors.mutedInk,
    height: 1.45,
  );
}

/// Shorthand: `context.tito.cardTitle`
extension TitoTextContext on BuildContext {
  TitoTextStyles get tito => TitoTextStyles(this);
  TitoHomeTextStyles get titoHome => TitoHomeTextStyles(this);
}

/// Explicitly enlarged dashboard styles. Secondary routes use [TitoTextStyles]
/// or [SecondaryTypography] directly, so page chrome and shared components no
/// longer depend on an inherited font-scale override.
final class TitoHomeTextStyles {
  const TitoHomeTextStyles(this.context);

  final BuildContext context;

  TextStyle _scale(TextStyle style) => TitoTypography.homeStyle(context, style);

  TextStyle get cardTitle => _scale(TitoTypography.cardTitle(context));
  TextStyle get cardSectionTitle =>
      _scale(TitoTypography.cardSectionTitle(context));
  TextStyle get cardBody => _scale(TitoTypography.cardBody(context));
  TextStyle get cardBodyEmphasis =>
      _scale(TitoTypography.cardBodyEmphasis(context));
  TextStyle get caption => _scale(TitoTypography.caption(context));
  TextStyle get captionStrong => _scale(TitoTypography.captionStrong(context));
  TextStyle get onDeepMetaLabel =>
      _scale(TitoTypography.onDeepMetaLabel(context));
  TextStyle get onDeepMetaValue =>
      _scale(TitoTypography.onDeepMetaValue(context));
  TextStyle get onDeepOverline =>
      _scale(TitoTypography.onDeepOverline(context));
  TextStyle get onDeepHeading => _scale(TitoTypography.onDeepHeading(context));
}

final class TitoTextStyles {
  const TitoTextStyles(this.context);

  final BuildContext context;

  TextStyle get pageTitleOnGradient =>
      TitoTypography.pageTitleOnGradient(context);
  TextStyle get pageSubtitleOnGradient =>
      TitoTypography.pageSubtitleOnGradient(context);
  TextStyle get pageNoteOnGradient =>
      TitoTypography.pageNoteOnGradient(context);
  TextStyle get cardTitle => TitoTypography.cardTitle(context);
  TextStyle get cardSectionTitle => TitoTypography.cardSectionTitle(context);
  TextStyle get cardBody => TitoTypography.cardBody(context);
  TextStyle get cardBodyStrong => TitoTypography.cardBodyStrong(context);
  TextStyle get cardBodyEmphasis => TitoTypography.cardBodyEmphasis(context);
  TextStyle get cardMuted => TitoTypography.cardMuted(context);
  TextStyle get cardLabel => TitoTypography.cardLabel(context);
  TextStyle get cardValue => TitoTypography.cardValue(context);
  TextStyle get cardValueLarge => TitoTypography.cardValueLarge(context);
  TextStyle get onDeepTitle => TitoTypography.onDeepTitle(context);
  TextStyle get onDeepSubtitle => TitoTypography.onDeepSubtitle(context);
  TextStyle get onDeepMetaLabel => TitoTypography.onDeepMetaLabel(context);
  TextStyle get onDeepMetaValue => TitoTypography.onDeepMetaValue(context);
  TextStyle get onDeepOverline => TitoTypography.onDeepOverline(context);
  TextStyle get onDeepHeading => TitoTypography.onDeepHeading(context);
  TextStyle get overline => TitoTypography.overline(context);
  TextStyle get caption => TitoTypography.caption(context);
  TextStyle get captionStrong => TitoTypography.captionStrong(context);
  TextStyle get chip => TitoTypography.chip(context);
  TextStyle get statusBadge => TitoTypography.statusBadge(context);
  TextStyle get dexNumber => TitoTypography.dexNumber(context);
  TextStyle get settingsTitle => TitoTypography.settingsTitle(context);
  TextStyle get accentCoral => TitoTypography.accentCoral(context);
  TextStyle get companionBubble => TitoTypography.companionBubble(context);
  TextStyle get companionName => TitoTypography.companionName(context);
  TextStyle get quickTileLabel => TitoTypography.quickTileLabel(context);
  TextStyle get errorDetail => TitoTypography.errorDetail(context);
}
