import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../music/notes.dart';
import '../theme/app_theme.dart';

/// How a key is drawn: coloured key and/or a hint dot with a letter.
class KeyMark {
  const KeyMark({this.fill, this.dot, this.label, this.faded = false});

  /// Colour of the whole key (pressed, selected, middle C…).
  final Color? fill;

  /// Colour of the hint dot.
  final Color? dot;
  final String? label;

  /// Hint outside the base octave.
  final bool faded;

  KeyMark merge(KeyMark other) => KeyMark(
    fill: other.fill ?? fill,
    dot: other.dot ?? dot,
    label: other.label ?? label,
    faded: other.dot != null ? other.faded : faded,
  );
}

/// A piano keyboard from [low] to [high] (extended to white keys at both ends).
/// [onKeyDown] receives every touch, with several fingers at once.
class PianoKeyboard extends StatelessWidget {
  const PianoKeyboard({
    super.key,
    required this.low,
    required this.high,
    this.marks = const {},
    this.onKeyDown,
    this.height,
  });

  final int low;
  final int high;
  final Map<int, KeyMark> marks;
  final ValueChanged<int>? onKeyDown;

  /// Defaults to a height proportional to the key width.
  final double? height;

  static ({int low, int high}) whiteBounds(int low, int high) {
    var lo = low, hi = high;
    while (isBlackKey(lo)) {
      lo--;
    }
    while (isBlackKey(hi)) {
      hi++;
    }
    return (low: lo, high: hi);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final b = whiteBounds(low, high);
    final whites = [
      for (var m = b.low; m <= b.high; m++)
        if (!isBlackKey(m)) m,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final keyWidth = width / whites.length;
        final h = height ?? (keyWidth * 5.2).clamp(90.0, 230.0);
        final layout = _KeyLayout(b.low, b.high, whites, Size(width, h));
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: onKeyDown == null
              ? null
              : (e) {
                  final key = layout.hit(e.localPosition);
                  if (key != null) onKeyDown!(key);
                },
          child: CustomPaint(
            size: Size(width, h),
            painter: _KeyboardPainter(layout, marks, colors),
          ),
        );
      },
    );
  }
}

class _KeyLayout {
  _KeyLayout(this.low, this.high, this.whites, this.size)
    : whiteWidth = size.width / whites.length,
      blackHeight = size.height * 0.62;

  final int low;
  final int high;
  final List<int> whites;
  final Size size;
  final double whiteWidth;
  final double blackHeight;

  Rect whiteRect(int index) =>
      Rect.fromLTWH(index * whiteWidth, 0, whiteWidth, size.height);

  /// Black key [midi]: centred on the line between its two white neighbours.
  Rect blackRect(int midi) {
    final nextWhite = whites.indexOf(midi + 1);
    final x = nextWhite * whiteWidth;
    final w = whiteWidth * 0.6;
    return Rect.fromLTWH(x - w / 2, 0, w, blackHeight);
  }

  Iterable<int> get blacks sync* {
    for (var m = low; m <= high; m++) {
      if (isBlackKey(m)) yield m;
    }
  }

  int? hit(Offset p) {
    if (p.dy < blackHeight) {
      for (final m in blacks) {
        if (blackRect(m).contains(p)) return m;
      }
    }
    final i = (p.dx / whiteWidth).floor();
    if (i < 0 || i >= whites.length) return null;
    return whites[i];
  }
}

class _KeyboardPainter extends CustomPainter {
  _KeyboardPainter(this.layout, this.marks, this.colors);

  final _KeyLayout layout;
  final Map<int, KeyMark> marks;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final gap = math.max(1.0, layout.whiteWidth * 0.06);
    final radius = Radius.circular(math.min(6, layout.whiteWidth * 0.18));
    final dotSize = math.min(layout.whiteWidth * 0.72, 30.0);

    for (var i = 0; i < layout.whites.length; i++) {
      final m = layout.whites[i];
      final r = layout.whiteRect(i).deflate(gap / 2);
      final mark = marks[m];
      canvas.drawRRect(
        RRect.fromRectAndCorners(r, bottomLeft: radius, bottomRight: radius),
        Paint()..color = mark?.fill ?? colors.keyWhite,
      );
      if (mark?.dot != null) {
        _dot(
          canvas,
          Offset(r.center.dx, r.bottom - dotSize * 0.85),
          dotSize,
          mark!,
          onDark: false,
        );
      }
    }
    for (final m in layout.blacks) {
      final r = layout.blackRect(m);
      final mark = marks[m];
      canvas.drawRRect(
        RRect.fromRectAndCorners(r, bottomLeft: radius, bottomRight: radius),
        Paint()..color = mark?.fill ?? colors.keyBlack,
      );
      if (mark?.dot != null) {
        final d = math.min(dotSize, r.width * 0.92);
        _dot(
          canvas,
          Offset(r.center.dx, r.bottom - d * 0.75),
          d,
          mark!,
          onDark: true,
        );
      }
    }
  }

  void _dot(
    Canvas canvas,
    Offset c,
    double size,
    KeyMark mark, {
    required bool onDark,
  }) {
    final color = mark.faded ? mark.dot!.withValues(alpha: 0.32) : mark.dot!;
    canvas.drawCircle(c, size / 2, Paint()..color = color);
    if (mark.label == null) return;
    final tp = TextPainter(
      text: TextSpan(
        text: mark.label,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontFamilyFallback: fontFallback,
          fontSize: size * (mark.label!.length > 1 ? 0.46 : 0.62),
          fontWeight: FontWeight.w800,
          color: mark.faded
              ? (onDark
                    ? Colors.white70
                    : colors.keyBlack.withValues(alpha: 0.7))
              : Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_KeyboardPainter old) =>
      old.marks != marks ||
      old.colors != colors ||
      old.layout.size != layout.size ||
      old.layout.low != layout.low ||
      old.layout.high != layout.high;
}
