import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A chord on the staff: its symbol and a small caption under it.
class StaffItem {
  const StaffItem(this.symbol, {this.caption});

  final String symbol;
  final String? caption;
}

/// The chords to play on staff lines: the current one at the cursor, the next ones
/// faded on its right. Slides left when the lesson moves on; shakes and turns red on
/// a wrong attempt.
class ChordStaff extends StatefulWidget {
  const ChordStaff({
    super.key,
    required this.items,
    required this.advanceCount,
    required this.feedbackSerial,
    required this.lastWasCorrect,
    this.currentWrong = false,
    this.onTapCurrent,
  });

  /// Current chord first.
  final List<StaffItem> items;

  /// Changes when the lesson moves to the next chord.
  final int advanceCount;

  /// Changes with each judged attempt.
  final int feedbackSerial;
  final bool lastWasCorrect;

  /// A wrong attempt was made on the current chord: drawn in red until it moves on.
  final bool currentWrong;
  final VoidCallback? onTapCurrent;

  @override
  State<ChordStaff> createState() => _ChordStaffState();
}

class _ChordStaffState extends State<ChordStaff> with TickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    value: 1,
  );
  StaffItem? _departed;
  bool _departedCorrect = true;

  @override
  void didUpdateWidget(ChordStaff old) {
    super.didUpdateWidget(old);
    final judged = widget.feedbackSerial != old.feedbackSerial;
    if (widget.advanceCount != old.advanceCount && old.items.isNotEmpty) {
      _departed = old.items.first;
      _departedCorrect = !judged || widget.lastWasCorrect;
      _slide.forward(from: 0);
    } else if (judged && !widget.lastWasCorrect) {
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, 140);
        return GestureDetector(
          onTapUp: widget.onTapCurrent == null
              ? null
              : (d) {
                  final cursor = size.width * 0.26;
                  if ((d.localPosition.dx - cursor).abs() < size.width * 0.2) {
                    widget.onTapCurrent!();
                  }
                },
          child: AnimatedBuilder(
            animation: Listenable.merge([_slide, _shake]),
            builder: (context, _) => CustomPaint(
              size: size,
              painter: _StaffPainter(
                items: widget.items,
                departed: _slide.value < 1 ? _departed : null,
                departedColor: _departedCorrect ? colors.green : colors.red,
                slide: Curves.easeOutCubic.transform(_slide.value),
                shake: _shake.value < 1
                    ? math.sin(_shake.value * math.pi * 6) *
                          10 *
                          (1 - _shake.value)
                    : 0,
                currentColor: widget.currentWrong ? colors.red : colors.text,
                colors: colors,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StaffPainter extends CustomPainter {
  _StaffPainter({
    required this.items,
    required this.departed,
    required this.departedColor,
    required this.slide,
    required this.shake,
    required this.currentColor,
    required this.colors,
  });

  final List<StaffItem> items;
  final StaffItem? departed;
  final Color departedColor;
  final double slide;
  final double shake;
  final Color currentColor;
  final AppColors colors;

  /// Space between two symbols, and the distance between the centres of two
  /// short ones (single letters sit on a regular grid).
  static const _gap = 30.0;
  static const _pitch = 67.0;

  TextPainter _symbol(String text, double fontSize, Color color) => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'Nunito',
        fontFamilyFallback: fontFallback,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    const spacing = 16.67;
    final linePaint = Paint()
      ..color = colors.staffLine
      ..strokeWidth = 1.8;
    for (var i = -2; i <= 2; i++) {
      final y = midY + i * spacing;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
    final cursorX = size.width * 0.26;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cursorX, midY),
          width: 5,
          height: spacing * 4 + 16,
        ),
        const Radius.circular(1),
      ),
      Paint()..color = colors.staffLine,
    );
    if (items.isEmpty) return;

    // Font size: the current chord must fit in about 60 % of the width.
    var fontSize = 42.0;
    final probe = _symbol(items.first.symbol, fontSize, colors.text);
    if (probe.width > size.width * 0.6) {
      fontSize *= size.width * 0.6 / probe.width;
    }

    // Positions: current centred on the cursor, the next ones after it.
    final all = [?departed, ...items];
    final painters = <TextPainter>[];
    for (var i = 0; i < all.length; i++) {
      final isDeparted = departed != null && i == 0;
      final isCurrent = i == (departed != null ? 1 : 0);
      final color = isDeparted
          ? departedColor.withValues(alpha: slide < 1 ? 1 - slide : 0)
          : isCurrent
          ? Color.lerp(
              colors.muted,
              currentColor,
              departed == null ? 1 : slide,
            )!
          : colors.muted.withValues(alpha: 0.5);
      painters.add(_symbol(all[i].symbol, fontSize, color));
    }
    final captions = [
      for (final item in all)
        item.caption == null
            ? null
            : (TextPainter(
                text: TextSpan(
                  text: item.caption,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontFamilyFallback: fontFallback,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.muted.withValues(alpha: 0.5),
                  ),
                ),
                textDirection: TextDirection.ltr,
              )..layout()),
    ];
    double widthOf(int i) =>
        math.max(painters[i].width, captions[i]?.width ?? 0);
    final xs = <double>[];
    var x = 0.0;
    for (var i = 0; i < painters.length; i++) {
      if (i > 0) {
        x += math.max(_pitch, widthOf(i - 1) / 2 + _gap + widthOf(i) / 2);
      }
      xs.add(x);
    }
    final currentIndex = departed != null ? 1 : 0;
    // During the slide, move from "departed at the cursor" to "current at the cursor".
    final anchor = departed != null ? xs[0] + (xs[1] - xs[0]) * slide : xs[0];
    final offset = cursorX - anchor;

    for (var i = 0; i < painters.length; i++) {
      final cx = xs[i] + offset + (i == currentIndex ? shake : 0);
      if (cx - widthOf(i) / 2 > size.width) break;
      final tp = painters[i];
      // Nunito's line box sits low: nudge so capitals centre on the middle line.
      tp.paint(canvas, Offset(cx - tp.width / 2, midY - tp.height / 2 + 6.5));
      final caption = all[i].caption;
      if (caption != null) {
        final cp = TextPainter(
          text: TextSpan(
            text: caption,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontFamilyFallback: fontFallback,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: i == currentIndex
                  ? colors.accent
                  : colors.muted.withValues(alpha: 0.5),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        cp.paint(canvas, Offset(cx - cp.width / 2, midY + spacing * 2 + 10));
      }
    }
  }

  @override
  bool shouldRepaint(_StaffPainter old) => true;
}
