// Renders the app icon (assets/icon/icon.png, 1024 px) from the Chords illustration:
//   flutter test tool/icon/render_icon_test.dart && python3 tool/icon/make_icons.py
import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pianochord/widgets/illustrations.dart';

import '../../test/support/fakes.dart';

void main() {
  testWidgets('app icon', (tester) async {
    await tester.runAsync(loadFonts);
    const size = 1024.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(const Rect.fromLTWH(0, 0, size, size),
        Paint()..color = const Color(0xFF113B53));
    // Keep the drawing inside the adaptive-icon safe zone (about 66 %).
    canvas.translate(size * 0.16, size * 0.17);
    ChordsIllustration().paint(canvas, const Size(size * 0.68, size * 0.62));
    final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
    final bytes = await tester.runAsync(
        () => image.toByteData(format: ui.ImageByteFormat.png));
    File('assets/icon/icon.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
