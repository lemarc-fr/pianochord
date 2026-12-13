import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../music/notes.dart';
import '../theme/app_theme.dart';

/// How a key is drawn: coloured key and/or a hint dot with a letter.
class KeyMark {
  const KeyMark({
    this.fill,
    this.dot,
    this.label,
    this.faded = false,
    this.root = false,
  });

  /// Colour of the whole key (pressed, selected, middle C…).
  final Color? fill;

  /// Colour of the hint dot.
  final Color? dot;
  final String? label;

  /// Hint outside the base octave.
  final bool faded;

  /// Hint on the chord's root: its letter is dark.
  final bool root;

  KeyMark merge(KeyMark other) => KeyMark(
    fill: other.fill ?? fill,
    dot: other.dot ?? dot,
    label: other.label ?? label,
    faded: other.dot != null ? other.faded : faded,
    root: other.dot != null ? other.root : root,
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
    this.aspect = 5.2,
    this.flat = false,
  });

  final int low;
  final int high;
  final Map<int, KeyMark> marks;
  final ValueChanged<int>? onKeyDown;

  /// Defaults to a height proportional to the key width.
  final double? height;

  /// Height of a white key / its width, when [height] is not given.
  final double aspect;

  /// Plain black and grey keys with square corners and hairline separators
  /// (used where the keyboard is a diagram, not an instrument).
  final bool flat;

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
        final h = height ?? (keyWidth * aspect).clamp(36.0, 230.0);
        final layout = _KeyLayout(
          b.low,
          b.high,
          whites,
          Size(width, h),
          blackRatio: flat ? 0.6 : 0.57,
        );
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
            painter: flat
                ? _FlatKeyboardPainter(layout, marks)
                : _KeyboardPainter(layout, marks, colors),
          ),
        );
      },
    );
  }
}

class _KeyLayout {
  _KeyLayout(
    this.low,
    this.high,
    this.whites,
    this.size, {
    double blackRatio = 0.57,
  }) : whiteWidth = size.width / whites.length,
       blackHeight = size.height * blackRatio;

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
    final radius = Radius.circular(math.min(3, layout.whiteWidth * 0.12));
    final dotSize = math.min(layout.whiteWidth * 0.68, 30.0);
    // Darker bottom edge: keys look slightly raised.
    final edge = math.max(1.0, size.height * 0.025);
    final whiteEdge = Color.lerp(colors.keyWhite, colors.keyBlack, 0.25)!;
    final blackEdge = Color.lerp(colors.keyBlack, Colors.black, 0.5)!;

    for (var i = 0; i < layout.whites.length; i++) {
      final m = layout.whites[i];
      final r = layout.whiteRect(i).deflate(gap / 2);
      final mark = marks[m];
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, radius),
        Paint()..color = whiteEdge,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(r.left, r.top, r.right, r.bottom - edge),
          radius,
        ),
        Paint()..color = mark?.fill ?? colors.keyWhite,
      );
      if (mark?.dot != null) {
        _dot(
          canvas,
          Offset(r.center.dx, r.bottom - dotSize * 1.13),
          dotSize,
          mark!,
        );
      }
    }
    for (final m in layout.blacks) {
      final r = layout.blackRect(m);
      final mark = marks[m];
      canvas.drawRRect(
        RRect.fromRectAndCorners(r, bottomLeft: radius, bottomRight: radius),
        Paint()..color = blackEdge,
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(r.left, r.top, r.right, r.bottom - edge * 1.4),
          bottomLeft: radius,
          bottomRight: radius,
        ),
        Paint()..color = mark?.fill ?? colors.keyBlack,
      );
      if (mark?.dot != null) {
        final d = math.min(dotSize, r.width * 1.15);
        _dot(canvas, Offset(r.center.dx, r.top + d * 0.62), d, mark!);
      }
    }
  }

  void _dot(Canvas canvas, Offset c, double size, KeyMark mark) {
    // Faded dots are opaque pale tints, also on black keys.
    final color = mark.faded
        ? Color.alphaBlend(mark.dot!.withValues(alpha: 0.32), colors.keyWhite)
        : mark.dot!;
    canvas.drawCircle(c, size / 2, Paint()..color = color);
    if (mark.label == null) return;
    final tp = TextPainter(
      text: TextSpan(
        text: mark.label,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontFamilyFallback: fontFallback,
          fontSize: size * (mark.label!.length > 1 ? 0.6 : 0.85),
          fontWeight: FontWeight.w800,
          height: 1,
          color: mark.root ? colors.keyBlack : Colors.white,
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

class _FlatKeyboardPainter extends CustomPainter {
  _FlatKeyboardPainter(this.layout, this.marks);

  final _KeyLayout layout;
  final Map<int, KeyMark> marks;

  static const _white = Color(0xFFE9E9E9);
  static const _line = Color(0xFFA9A9A9);

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = _line
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < layout.whites.length; i++) {
      final r = layout.whiteRect(i);
      canvas.drawRect(
        r,
        Paint()..color = marks[layout.whites[i]]?.fill ?? _white,
      );
      if (i > 0) canvas.drawLine(r.topLeft, r.bottomLeft, line);
    }
    canvas.drawRect(Offset.zero & size, line);
    for (final m in layout.blacks) {
      canvas.drawRect(
        layout.blackRect(m),
        Paint()..color = marks[m]?.fill ?? Colors.black,
      );
    }
  }

  @override
  bool shouldRepaint(_FlatKeyboardPainter old) =>
      old.marks != marks ||
      old.layout.size != layout.size ||
      old.layout.low != layout.low ||
      old.layout.high != layout.high;
}
