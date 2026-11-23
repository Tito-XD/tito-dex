import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/motion_preferences.dart';
import '../theme/tito_motion.dart';
import '../theme/tito_typography.dart';

/// A mechanical odometer for one visible metric. When the value changes it
/// travels through every value in between: the last column rolls past each
/// digit, and a higher column only turns while the column below it rolls from
/// 9 to 0. 120 → 136 rolls the ones 0→1→…→9→0→…→6 while the tens turn once;
/// 95 → 105 brings the hundreds column in as the count passes 99. Rolling up
/// means the value grows, rolling down that it shrinks. With [countUp] the
/// first presentation (and a new [identity]) counts in from zero.
///
/// [identity] names the metric slot for as long as its page lives. The last
/// value shown per identity is remembered, so a slot that is rebuilt (a range
/// gaining its minimum, a card that briefly had no result) rolls on from what
/// it showed instead of counting up from zero again.
/// A change that arrives mid-roll continues from the reading on screen, so
/// held arrows keep the wheels turning toward the latest value.
/// Assistive technology and every caller read [value]; the rolling frames are
/// decoration. App/system reduced motion and hidden tabs show the final value
/// at once.
class TitoAnimatedNumber extends StatefulWidget {
  const TitoAnimatedNumber({
    super.key,
    required this.value,
    required this.identity,
    this.style,
    this.textKey,
    this.fractionDigits = 0,
    this.suffix = '',
    this.countUp = false,
  });

  final num value;
  final Object identity;
  final TextStyle? style;

  /// Key of the plain [Text] painted at rest.
  final Key? textKey;

  /// Digits after the decimal point, for percentages such as `29.7`.
  final int fractionDigits;

  /// Appended after the number (`%`, `×`); it does not roll.
  final String suffix;

  /// Roll in from zero when the result first appears or its subject changes.
  final bool countUp;

  @override
  State<TitoAnimatedNumber> createState() => TitoAnimatedNumberState();
}

@visibleForTesting
class TitoAnimatedNumberState extends State<TitoAnimatedNumber>
    with SingleTickerProviderStateMixin {
  /// Last value painted per identity; bounded, oldest dropped first.
  static final _memory = <Object, num>{};

  /// Forgets every remembered value, so tests start from a clean slate.
  @visibleForTesting
  static void debugResetMemory() => _memory.clear();

  static void _remember(Object identity, num value) {
    _memory.remove(identity);
    _memory[identity] = value;
    if (_memory.length > 128) _memory.remove(_memory.keys.first);
  }

  late final AnimationController _controller;
  bool _tickerEnabled = true;
  bool _systemReduced = false;
  bool _entered = false;
  Curve _curve = Curves.easeOutCubic;

  /// Roll endpoints in display units (value × 10^fractionDigits).
  double _from = 0;
  double _to = 0;

  double? _digitWidth;
  TextStyle? _measuredStyle;
  TextScaler? _measuredScaler;

  bool get _canAnimate =>
      _tickerEnabled &&
      !_systemReduced &&
      motionPreferences.listAnimationsEnabled;

  bool get _rolling => _controller.isAnimating;

  double get _scale => math.pow(10, widget.fractionDigits).toDouble();

  /// [value] in whole display units, matching the text shown at rest.
  double _unitsOf(num value) => (value * _scale).roundToDouble();

  /// Current reading in display units.
  double get _units {
    if (!_rolling) return _unitsOf(widget.value);
    return _from + (_to - _from) * _curve.transform(_controller.value);
  }

  /// What the odometer reads right now (nearest whole display unit); the final
  /// text at rest. Lets tests follow the roll without reading pixels.
  @visibleForTesting
  String get displayedText {
    if (!_rolling) return _text(widget.value);
    return _text(_units.round() / _scale);
  }

  String _text(num value) {
    final number = widget.fractionDigits == 0
        ? '${value.round()}'
        : value.toDouble().toStringAsFixed(widget.fractionDigits);
    return '$number${widget.suffix}';
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, value: 1)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) setState(() {});
      });
    motionPreferences.addListener(_motionChanged);
  }

  void _snap() => _controller.value = 1;

  /// Rolls from [from] (display units) to the current value.
  void _roll(double from, {required bool entry}) {
    final to = _unitsOf(widget.value);
    // Signs never roll; the odometer only turns over non-negative readings.
    if (from == to || from < 0 || to < 0) return _snap();
    _from = from;
    _to = to;
    _curve = entry ? Curves.easeOutQuart : Curves.easeOutCubic;
    _controller.duration = entry ? TitoMotion.countUp : TitoMotion.odometer;
    _controller.forward(from: 0);
  }

  /// Entrance for a new slot: roll on from what this identity showed last,
  /// or count up from zero the first time it appears.
  void _countUp() {
    final last = _memory[widget.identity];
    if (last != null) {
      _roll(_unitsOf(last), entry: false);
    } else {
      _roll(0, entry: true);
    }
  }

  void _motionChanged() {
    if (!_canAnimate) setState(_snap);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _systemReduced = MediaQuery.disableAnimationsOf(context);
    if (!_canAnimate) {
      _snap();
    } else if (!_entered && widget.countUp) {
      _countUp();
    }
    _entered = true;
    _remember(widget.identity, widget.value);
  }

  @override
  void didUpdateWidget(covariant TitoAnimatedNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update(oldWidget);
    _remember(widget.identity, widget.value);
  }

  void _update(TitoAnimatedNumber oldWidget) {
    if (oldWidget.identity != widget.identity) {
      // A new subject is a new result: roll it in.
      _snap();
      if (widget.countUp && _canAnimate) _countUp();
    } else if (!_canAnimate) {
      _snap();
    } else if (oldWidget.fractionDigits != widget.fractionDigits) {
      _snap();
    } else if (_text(oldWidget.value) != _text(widget.value)) {
      // Continue from what is painted, including an interrupted roll.
      final from = _rolling ? _units : _unitsOf(oldWidget.value);
      _roll(from, entry: false);
    }
  }

  @override
  void dispose() {
    motionPreferences.removeListener(_motionChanged);
    _controller.dispose();
    super.dispose();
  }

  double _measureDigit(TextStyle style, TextScaler scaler) {
    if (_measuredStyle != style || _measuredScaler != scaler) {
      _digitWidth = null;
      _measuredStyle = style;
      _measuredScaler = scaler;
    }
    return _digitWidth ??= () {
      // Tabular figures: every digit has this advance.
      final painter = TextPainter(
        text: TextSpan(text: '0', style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.style ?? DefaultTextStyle.of(context).style;
    final style = TitoTypography.numeric(base);
    final scaler = MediaQuery.textScalerOf(context);
    final finalText = _text(widget.value);
    return Semantics(
      label: finalText,
      // Rolling frames are decoration; assistive technology reads the result.
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (!_canAnimate || !_rolling) {
            return Text(
              finalText,
              key: widget.textKey,
              maxLines: 1,
              softWrap: false,
              style: style,
            );
          }
          return _Odometer(
            units: _units,
            columns: math.max(
              math.max(_digitCount(_from), _digitCount(_to)),
              widget.fractionDigits + 1,
            ),
            fractionDigits: widget.fractionDigits,
            suffix: widget.suffix,
            style: style,
            digitWidth: _measureDigit(style, scaler),
          );
        },
      ),
    );
  }

  static int _digitCount(double units) {
    final whole = units.round().abs();
    return whole == 0 ? 1 : '$whole'.length;
  }
}

/// One frame of the odometer: [columns] digit wheels reading [units], with a
/// decimal point before the last [fractionDigits] columns.
class _Odometer extends StatelessWidget {
  const _Odometer({
    required this.units,
    required this.columns,
    required this.fractionDigits,
    required this.suffix,
    required this.style,
    required this.digitWidth,
  });

  final double units;
  final int columns;
  final int fractionDigits;
  final String suffix;
  final TextStyle style;
  final double digitWidth;

  /// Wheel position of column [i] (0 = last): whole turns of 10^i, plus the
  /// carry while every column below it rolls from 9 to 0.
  double _position(int i) {
    final place = math.pow(10, i).toDouble();
    final turns = (units / place).floorToDouble();
    final below = units - turns * place;
    return turns + math.max(0.0, below - (place - 1));
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = columns - 1; i >= 0; i--) {
      // Columns left of the units digit may be a leading zero, shown blank.
      final leading = i > fractionDigits;
      children.add(
        _Wheel(
          position: _position(i),
          leading: leading,
          style: style,
          digitWidth: digitWidth,
        ),
      );
      if (i == fractionDigits && fractionDigits > 0) {
        children.add(Text('.', style: style, maxLines: 1));
      }
    }
    if (suffix.isNotEmpty) {
      children.add(Text(suffix, style: style, maxLines: 1, softWrap: false));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: children,
    );
  }
}

/// One digit wheel. [position] counts whole turns (its digit is the position
/// mod 10); the two digits either side of it are painted, offset by the
/// fraction. A leading wheel shows turn 0 as blank and narrows as it does.
class _Wheel extends StatelessWidget {
  const _Wheel({
    required this.position,
    required this.leading,
    required this.style,
    required this.digitWidth,
  });

  final double position;
  final bool leading;
  final TextStyle style;
  final double digitWidth;

  String _glyph(int turn) => leading && turn <= 0 ? '' : '${turn % 10}';

  @override
  Widget build(BuildContext context) {
    final lower = position.floor();
    final width = leading ? digitWidth * position.clamp(0.0, 1.0) : digitWidth;
    // An empty line sets the wheel height and baseline; digits are laid out
    // at its top and only translated while painting.
    return SizedBox(
      width: width,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Text('', style: style, maxLines: 1),
            for (final turn in [lower, lower + 1])
              Positioned(
                left: (width - digitWidth) / 2,
                top: 0,
                width: digitWidth,
                child: FractionalTranslation(
                  // Larger digits wait below and roll up into place.
                  translation: Offset(0, turn - position),
                  child: Text(
                    _glyph(turn),
                    style: style,
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
