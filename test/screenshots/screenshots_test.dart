// Renders the main screens to PNG files with the real fonts, for a visual check:
//   SCREENSHOT_DIR=build/screenshots flutter test test/screenshots
import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pianochord/music/chords.dart';
import 'package:pianochord/screens/devices_screen.dart';
import 'package:pianochord/screens/home_screen.dart';
import 'package:pianochord/screens/instructions_screen.dart';
import 'package:pianochord/screens/lesson_screen.dart';
import 'package:pianochord/screens/lesson_settings_screen.dart';
import 'package:pianochord/screens/mic_settings_screen.dart';
import 'package:pianochord/screens/piano_config_screen.dart';
import 'package:pianochord/state/settings.dart';

import '../audio/audio_fixtures.dart';
import '../support/fakes.dart';

final _dir = Platform.environment['SCREENSHOT_DIR'];

void main() {
  final key = GlobalKey();

  Future<void> shoot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_dir/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  Future<TestApp> open(
    WidgetTester tester,
    Widget home, {
    ThemeMode theme = ThemeMode.dark,
    Locale locale = const Locale('en'),
  }) async {
    setPhoneSize(tester, size: const Size(400, 860));
    await tester.runAsync(loadFonts);
    final app = await TestApp.create(locale: locale);
    app.settings.themeMode = theme;
    app.settings.setLesson(
      LessonModule.chords,
      LessonSettings(roots: {7}, qualities: {QualityGroup.major}),
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: app.widget(home: home),
      ),
    );
    await tester.pumpAndSettle();
    return app;
  }

  final skip = _dir == null;

  testWidgets('home', skip: skip, (tester) async {
    await open(tester, const HomeScreen());
    await shoot(tester, '01-home');
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await shoot(tester, '02-home-scrolled');
  });
  testWidgets('home light fr', skip: skip, (tester) async {
    await open(
      tester,
      const HomeScreen(),
      theme: ThemeMode.light,
      locale: const Locale('fr'),
    );
    await shoot(tester, '03-home-light-fr');
  });
  testWidgets('lesson', skip: skip, (tester) async {
    final app = await open(
      tester,
      const LessonScreen(module: LessonModule.chords),
    );
    await shoot(tester, '04-lesson-chords');
    await tester.runAsync(() async {
      app.micSource.feed(List.filled(8192, 0.0));
      app.micSource.feed(
        playedChord(const Chord(7, ChordQuality.major).voicingFrom(55))
            .sublist(0, 30000),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump(const Duration(milliseconds: 120));
    await shoot(tester, '05-lesson-after-correct');
  });
  testWidgets('new modules', skip: skip, (tester) async {
    await open(tester, const HomeScreen());
    await tester.drag(find.byType(ListView), const Offset(0, -1500));
    await shoot(tester, '20-home-slash');
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await shoot(tester, '21-home-scales');
  });
  testWidgets('slash chords', skip: skip, (tester) async {
    await open(tester, const LessonScreen(module: LessonModule.slashChords));
    await shoot(tester, '22-lesson-slash');
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await shoot(tester, '23-settings-slash');
  });
  testWidgets('scales', skip: skip, (tester) async {
    await open(tester, const LessonScreen(module: LessonModule.scales));
    await shoot(tester, '24-lesson-scales');
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await shoot(tester, '25-settings-scales');
  });
  testWidgets('inversions', skip: skip, (tester) async {
    await open(tester, const LessonScreen(module: LessonModule.inversions));
    await shoot(tester, '06-lesson-inversions');
  });
  testWidgets('progressions', skip: skip, (tester) async {
    await open(tester, const LessonScreen(module: LessonModule.progressions));
    await shoot(tester, '07-lesson-progressions');
  });
  testWidgets('settings', skip: skip, (tester) async {
    await open(tester, const LessonSettingsScreen(module: LessonModule.chords));
    await shoot(tester, '08-lesson-settings');
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await shoot(tester, '09-lesson-settings-end');
  });
  testWidgets('instructions', skip: skip, (tester) async {
    await open(tester, const InstructionsScreen());
    await shoot(tester, '10-instructions');
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await shoot(tester, '11-instructions-more');
  });
  testWidgets('piano config', skip: skip, (tester) async {
    await open(tester, const PianoConfigScreen());
    await shoot(tester, '12-piano-config');
  });
  testWidgets('mic settings', skip: skip, (tester) async {
    final app = await open(tester, const MicSettingsScreen());
    await tester.runAsync(() async {
      app.micSource.feed(List.filled(8192, 0.0));
      app.micSource.feed(playedChord([52, 55, 59, 62]).sublist(0, 30000));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await shoot(tester, '13-mic-settings');
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await shoot(tester, '14-mic-settings-end');
  });
  testWidgets('devices', skip: skip, (tester) async {
    await open(tester, const DevicesScreen());
    await shoot(tester, '15-devices');
  });
}
