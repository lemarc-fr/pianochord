/// Drawings for the home cards and the instructions.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

const _ink = Color(0xFF111111);
const _yellow = Color(0xFFFFC107);
const _blue = Color(0xFF29B6F6);
const _purple = Color(0xFFA855F7);
const _red = Color(0xFFEF4444);
const _darkBlue = Color(0xFF1565C0);
const _green = Color(0xFF22C55E);
const _orange = Color(0xFFF97316);

void _text(
  Canvas canvas,
  String text,
  Offset center,
  double size, {
  Color color = _ink,
  FontWeight weight = FontWeight.w900,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'Nunito',
        fontFamilyFallback: fontFallback,
        fontSize: size,
        fontWeight: weight,
        color: color,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
}

/// Cartoon keyboard with a thick outline.
void _miniPiano(Canvas canvas, Rect r, double stroke) {
  final outline = Paint()
    ..color = _ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = stroke;
  final rr = RRect.fromRectAndRadius(r, Radius.circular(r.height * 0.12));
  canvas.drawRRect(rr, Paint()..color = Colors.white);
  const whites = 7;
  final w = r.width / whites;
  for (var i = 1; i < whites; i++) {
    canvas.drawLine(
      Offset(r.left + i * w, r.top),
      Offset(r.left + i * w, r.bottom),
      outline..strokeWidth = stroke * 0.7,
    );
  }
  for (final i in [1, 2, 4, 5, 6]) {
    final x = r.left + i * w;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - w * 0.3, r.top, w * 0.6, r.height * 0.6),
        Radius.circular(w * 0.15),
      ),
      Paint()..color = _ink,
    );
  }
  canvas.drawRRect(rr, outline..strokeWidth = stroke);
}

void _badge(
  Canvas canvas,
  Offset c,
  double radius,
  Color color,
  String label,
  double stroke,
  double fontSize,
) {
  canvas.drawCircle(c, radius, Paint()..color = color);
  canvas.drawCircle(
    c,
    radius,
    Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke,
  );
  if (label.isNotEmpty) _text(canvas, label, c, fontSize);
}

/// Home cards draw in dp around the centre of a 136 dp tall box, and scale
/// with the box height.
void _homeCardTransform(Canvas canvas, Size size) {
  canvas.translate(size.width / 2, size.height / 2);
  canvas.scale(size.height / 136);
}

/// Home card: C, Am, G7 bubbles behind a keyboard.
class ChordsIllustration extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    _homeCardTransform(canvas, size);
    const stroke = 2.0;
    _badge(canvas, const Offset(-34.6, -7), 17.3, _yellow, '', stroke, 0);
    _text(canvas, 'C', const Offset(-36.5, -6.5), 24);
    _badge(canvas, const Offset(34.4, -6.7), 17.3, _purple, '', stroke, 0);
    _text(canvas, 'G', const Offset(32, -4), 19);
    _text(canvas, '7', const Offset(42, -12.5), 12);
    _badge(canvas, const Offset(0, -17.8), 22.2, _blue, 'Am', stroke, 21);
    _miniPiano(canvas, const Rect.fromLTWH(-53, 4.6, 106, 35.4), stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Home card: a chord (G) over another bass note (C), shown on a keyboard.
class SlashChordsIllustration extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    _homeCardTransform(canvas, size);
    const stroke = 2.0;
    _miniPiano(canvas, const Rect.fromLTWH(-53, 8, 106, 32), stroke);
    // The bass key, marked like a hint.
    _badge(canvas, const Offset(-45.4, 32), 5.5, _blue, '', stroke, 0);
    canvas.drawLine(
      const Offset(9, -42),
      const Offset(-9, 0),
      Paint()
        ..color = _ink
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    _badge(canvas, const Offset(-27, -25), 17.3, _yellow, 'G', stroke, 24);
    _badge(canvas, const Offset(27, -15), 17.3, _blue, 'C', stroke, 24);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Home card: a rising staircase of coloured notes above a keyboard.
class ScalesIllustration extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    _homeCardTransform(canvas, size);
    const stroke = 2.0;
    _miniPiano(canvas, const Rect.fromLTWH(-53, 12, 106, 30), stroke);
    const colors = [
      _red,
      _orange,
      _yellow,
      _green,
      _blue,
      _darkBlue,
      _purple,
      _red,
    ];
    for (var i = 0; i < colors.length; i++) {
      _badge(
        canvas,
        Offset(-47 + i * 13.4, 0 - i * 6.2),
        6.6,
        colors[i],
        '',
        stroke,
        0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Home card: three stacks of coloured notes rotating.
class InversionsIllustration extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    _homeCardTransform(canvas, size);
    canvas.scale(0.49);
    canvas.translate(-130, -105);
    const stacks = [
      [_red, _darkBlue, _green],
      [_darkBlue, _green, _red],
      [_green, _red, _darkBlue],
    ];
    const r = 22.0;
    for (var col = 0; col < 3; col++) {
      final x = 55.0 + col * 75;
      for (var row = 0; row < 3; row++) {
        final c = Offset(x, 70.0 + row * 40);
        canvas.drawCircle(c, r, Paint()..color = stacks[col][row]);
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..color = _ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4,
        );
      }
    }
    final arrow = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    // Top arc from stack 1 to stack 2, bottom arc from stack 2 to stack 3.
    final top = Path()
      ..moveTo(62, 40)
      ..quadraticBezierTo(95, 5, 125, 38);
    canvas.drawPath(top, arrow);
    canvas.drawPath(
      Path()
        ..moveTo(112, 34)
        ..lineTo(127, 42)
        ..lineTo(128, 25),
      arrow,
    );
    final bottom = Path()
      ..moveTo(140, 172)
      ..quadraticBezierTo(175, 205, 200, 168);
    canvas.drawPath(bottom, arrow);
    canvas.drawPath(
      Path()
        ..moveTo(188, 170)
        ..lineTo(202, 164)
        ..lineTo(205, 180),
      arrow,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Home card: I → V → vi → IV tiles.
class ProgressionsIllustration extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    _homeCardTransform(canvas, size);
    canvas.scale(0.5);
    canvas.translate(-150, -128);
    const labels = ['I', 'V', 'vi', 'IV'];
    const colors = [_yellow, _blue, _purple, _green];
    final outline = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5;
    for (var i = 0; i < 4; i++) {
      final x = 18.0 + i * 70;
      final y = i.isEven ? 62.0 : 92.0;
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, 54, 54),
        const Radius.circular(14),
      );
      canvas.drawRRect(r, Paint()..color = colors[i]);
      canvas.drawRRect(r, outline);
      _text(canvas, labels[i], r.center, labels[i].length > 1 ? 24 : 28);
      if (i < 3) {
        final from = Offset(x + 56, y + 27);
        final to = Offset(x + 68, (i + 1).isEven ? 89 : 119);
        canvas.drawLine(from, to, outline..strokeCap = StrokeCap.round);
      }
    }
    _miniPiano(canvas, const Rect.fromLTWH(95, 160, 110, 34), 4);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

enum InputKind { usb, bluetooth, microphone, onScreen }

/// Instructions: keyboard → phone, with a cable, Bluetooth or sound waves.
class InputIllustration extends CustomPainter {
  InputIllustration(this.kind);

  final InputKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width / 360, size.height / 220);
    canvas.translate(size.width / 2 - 180 * s, size.height / 2 - 110 * s);
    canvas.scale(s);
    if (kind == InputKind.onScreen) {
      _tablet(canvas, const Rect.fromLTWH(80, 20, 200, 150), highlight: true);
      // Finger tap.
      canvas.drawCircle(
        const Offset(150, 150),
        16,
        Paint()..color = _blue.withValues(alpha: 0.35),
      );
      canvas.drawCircle(const Offset(150, 150), 7, Paint()..color = _blue);
      return;
    }
    _keyboard(canvas, const Rect.fromLTWH(4, 80, 120, 54));
    _tablet(canvas, const Rect.fromLTWH(250, 60, 106, 74), highlight: true);
    final mid = const Offset(186, 107);
    switch (kind) {
      case InputKind.usb:
        final cable = Paint()
          ..color = const Color(0xFF263238)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round;
        final path = Path()
          ..moveTo(124, 100)
          ..cubicTo(170, 100, 160, 165, 200, 160)
          ..cubicTo(235, 156, 225, 110, 250, 112);
        canvas.drawPath(path, cable);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: const Offset(246, 112),
              width: 12,
              height: 9,
            ),
            const Radius.circular(2),
          ),
          Paint()..color = const Color(0xFF90A4AE),
        );
      case InputKind.bluetooth:
        _waves(canvas, mid);
        final bt = Paint()
          ..color = _darkBlue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(
          Path()
            ..moveTo(176, 50)
            ..lineTo(196, 68)
            ..lineTo(186, 76)
            ..lineTo(186, 36)
            ..lineTo(196, 44)
            ..lineTo(176, 62),
          bt,
        );
      case InputKind.microphone:
        _waves(canvas, mid);
      case InputKind.onScreen:
        break;
    }
  }

  void _waves(Canvas canvas, Offset c) {
    for (var i = 0; i < 6; i++) {
      final r = 10.0 + i * 8;
      canvas.drawArc(
        Rect.fromCircle(center: c - const Offset(40, 0), radius: r),
        -0.55,
        1.1,
        false,
        Paint()
          ..color = Color.lerp(
            const Color(0xFF90CAF9),
            const Color(0xFF1E6FD9),
            i / 5,
          )!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 + i * 0.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _keyboard(Canvas canvas, Rect r) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(5)),
      Paint()..color = const Color(0xFF1F2328),
    );
    final keys = Rect.fromLTRB(
      r.left + 18,
      r.top + 22,
      r.right - 4,
      r.bottom - 4,
    );
    canvas.drawRect(keys, Paint()..color = Colors.white);
    final n = 14;
    final w = keys.width / n;
    final line = Paint()
      ..color = const Color(0xFF555555)
      ..strokeWidth = 0.8;
    for (var i = 1; i < n; i++) {
      canvas.drawLine(
        Offset(keys.left + i * w, keys.top),
        Offset(keys.left + i * w, keys.bottom),
        line,
      );
    }
    for (var i = 0; i < n; i++) {
      if (const {0, 3}.contains(i % 7)) continue;
      final x = keys.left + i * w;
      canvas.drawRect(
        Rect.fromLTWH(x - w * 0.3, keys.top, w * 0.6, keys.height * 0.6),
        Paint()..color = const Color(0xFF1F2328),
      );
    }
    // Knobs and pitch wheels.
    for (var i = 0; i < 6; i++) {
      canvas.drawCircle(
        Offset(r.left + 34 + i * 9.0, r.top + 9),
        2.5,
        Paint()..color = const Color(0xFF9AA0A6),
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(r.left + 4, r.top + 26, 9, 22),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF3C4043),
    );
  }

  void _tablet(Canvas canvas, Rect r, {bool highlight = false}) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(9)),
      Paint()..color = const Color(0xFF111418),
    );
    final screen = r.deflate(5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(screen, const Radius.circular(5)),
      Paint()..color = const Color(0xFF263238),
    );
    // Chord letters.
    const letters = ['C', 'E', 'G', 'C'];
    final bw = screen.width / 5;
    for (var i = 0; i < 4; i++) {
      final box = Rect.fromLTWH(
        screen.left + bw * 0.5 + i * bw * 1.05,
        screen.top + 6,
        bw * 0.85,
        screen.height * 0.26,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(3)),
        Paint()..color = const Color(0xFF37474F),
      );
      _text(
        canvas,
        letters[i],
        box.center,
        box.height * 0.62,
        color: Colors.white,
        weight: FontWeight.w700,
      );
      canvas.drawLine(
        Offset(box.left + 3, box.bottom + 3),
        Offset(box.right - 3, box.bottom + 3),
        Paint()
          ..color = _green
          ..strokeWidth = 2,
      );
    }
    // Level bars.
    final barsTop = screen.top + screen.height * 0.4;
    for (var i = 0; i < 20; i++) {
      final h = (math.sin(i * 0.9) * 0.5 + 0.6) * screen.height * 0.12;
      canvas.drawRect(
        Rect.fromLTWH(
          screen.left + 8 + i * (screen.width - 16) / 20,
          barsTop + screen.height * 0.12 - h,
          1.6,
          h,
        ),
        Paint()..color = _green,
      );
    }
    // Keyboard with the chord keys in blue.
    final keys = Rect.fromLTRB(
      screen.left + 4,
      screen.top + screen.height * 0.58,
      screen.right - 4,
      screen.bottom - 4,
    );
    canvas.drawRect(keys, Paint()..color = Colors.white);
    const n = 10;
    final w = keys.width / n;
    for (var i = 0; i < n; i++) {
      if (highlight && const {0, 2, 4}.contains(i)) {
        canvas.drawRect(
          Rect.fromLTWH(keys.left + i * w, keys.top, w, keys.height),
          Paint()..color = const Color(0xFF64B5F6),
        );
      }
      if (i > 0) {
        canvas.drawLine(
          Offset(keys.left + i * w, keys.top),
          Offset(keys.left + i * w, keys.bottom),
          Paint()
            ..color = const Color(0xFF555555)
            ..strokeWidth = 0.6,
        );
      }
    }
    for (var i = 1; i < n; i++) {
      if (const {3, 7}.contains(i)) continue;
      canvas.drawRect(
        Rect.fromLTWH(
          keys.left + i * w - w * 0.28,
          keys.top,
          w * 0.56,
          keys.height * 0.58,
        ),
        Paint()..color = const Color(0xFF111418),
      );
    }
  }

  @override
  bool shouldRepaint(InputIllustration old) => old.kind != kind;
}
