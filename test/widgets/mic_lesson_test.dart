import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pianochord/music/chords.dart';
import 'package:pianochord/platform/midi_source.dart';
import 'package:pianochord/screens/lesson_screen.dart';
import 'package:pianochord/services/mic_service.dart';
import 'package:pianochord/state/settings.dart';

import '../audio/audio_fixtures.dart';
import '../support/fakes.dart';

/// The score is read out by the staff (it is not shown on screen).
Finder stats(String text) => find.byWidgetPredicate(
  (w) => w is Semantics && (w.properties.value ?? '').contains(text),
);

/// The whole microphone path without the platform: audio → recognition → lesson.
void main() {
  testWidgets('a C major chord heard by the microphone counts as correct', (
    tester,
  ) async {
    setPhoneSize(tester);
    final app = await TestApp.create();
    app.settings.setLesson(
      LessonModule.chords,
      LessonSettings(roots: {0}, qualities: {QualityGroup.major}),
    );
    await tester.pumpWidget(
      app.widget(home: const LessonScreen(module: LessonModule.chords)),
    );
    await tester.pumpAndSettle();
    expect(app.mic.status, MicStatus.listening);

    await tester.runAsync(() async {
      app.micSource.feed(List.filled(8192, 0.0));
      app.micSource.feed(
        playedChord(const Chord(0, ChordQuality.major).voicingFrom(60)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(stats('1 correct'), findsOneWidget);
    expect(
      app.mic.recognized.single.chord.samePitchClasses(
        const Chord(0, ChordQuality.major),
      ),
      isTrue,
    );

    // A wrong chord (A minor), after a silence.
    await tester.runAsync(() async {
      app.micSource.feed(List.filled(8192, 0.0));
      app.micSource.feed(
        playedChord(const Chord(9, ChordQuality.minor).voicingFrom(57)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(stats('1 wrong'), findsOneWidget);
  });

  testWidgets('connecting a MIDI keyboard pauses the microphone', (
    tester,
  ) async {
    setPhoneSize(tester);
    final app = await TestApp.create();
    app.midiSource.list = [
      const MidiDeviceInfo(
        id: 'usb:1',
        name: 'Keystation',
        transport: MidiTransport.usb,
      ),
    ];
    await tester.pumpWidget(
      app.widget(home: const LessonScreen(module: LessonModule.chords)),
    );
    await tester.pumpAndSettle();
    expect(app.micSource.running, isTrue);
    await tester.runAsync(() async {
      await app.midi.refresh(autoConnect: true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pumpAndSettle();
    expect(app.midi.isConnected, isTrue);
    expect(app.micSource.running, isFalse);
    expect(app.mic.status, MicStatus.pausedForMidi);

    // Playing the chord on the MIDI keyboard.
    app.settings.setLesson(
      LessonModule.chords,
      LessonSettings(roots: {0}, qualities: {QualityGroup.major}),
    );
    await tester.pumpAndSettle();
    for (final n in [60, 64, 67]) {
      app.midiSource.send(MidiNote(n, 90, on: true));
    }
    await tester.pumpAndSettle();
    expect(stats('1 correct'), findsOneWidget);
  });

  testWidgets('a refused microphone falls back to the on-screen keyboard', (
    tester,
  ) async {
    setPhoneSize(tester);
    final app = await TestApp.create(micSource: FakeMicSource(deny: true));
    await tester.pumpWidget(
      app.widget(home: const LessonScreen(module: LessonModule.chords)),
    );
    await tester.pumpAndSettle();
    expect(app.mic.status, MicStatus.denied);
    expect(find.textContaining('Microphone access refused'), findsOneWidget);
    expect(find.byIcon(Icons.mic_off_rounded), findsWidgets);
  });
}
