import 'dart:math' as math;

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pianochord/audio/chord_detector.dart';
import 'package:pianochord/music/chords.dart';
import 'package:pianochord/music/scales.dart';
import 'package:pianochord/music/slash_chords.dart';
import 'package:pianochord/state/lesson_controller.dart';
import 'package:pianochord/state/settings.dart';

LessonController onlyCMajor({
  LessonModule module = LessonModule.chords,
  LessonSettings? s,
}) => LessonController(
  module: module,
  settings: s ?? LessonSettings(roots: {0}, qualities: {QualityGroup.major}),
  random: math.Random(1),
);

void main() {
  test('generates chords from the chosen roots and qualities', () {
    final l = LessonController(
      module: LessonModule.chords,
      settings: LessonSettings(
        roots: {2, 9},
        qualities: {QualityGroup.minor, QualityGroup.seventh},
      ),
      random: math.Random(3),
    );
    final seen = <Chord>{};
    for (var i = 0; i < 60; i++) {
      seen.add(l.current.chord);
      l.skip();
    }
    expect(seen.map((c) => c.root).toSet(), {2, 9});
    expect(seen.map((c) => c.quality).toSet(), {
      ChordQuality.minor,
      ChordQuality.dominant7,
    });
  });

  test('inversions lesson only asks for inversions that exist', () {
    final l = LessonController(
      module: LessonModule.inversions,
      settings: LessonSettings(
        roots: {0},
        qualities: {QualityGroup.major},
        inversions: {2, 3},
      ),
      random: math.Random(2),
    );
    for (var i = 0; i < 30; i++) {
      expect(l.current.chord.inversion, 2);
      l.skip();
    }
  });

  test('on-screen keyboard: correct chord moves on, wrong chord does not', () {
    fakeAsync((async) {
      final l = onlyCMajor();
      l.tapKey(60);
      l.tapKey(64);
      expect(l.correct, 0);
      l.tapKey(67);
      expect(l.correct, 1);
      expect(l.selectionResult, AttemptResult.correct);
      expect(l.advanceCount, 1);
      async.elapse(const Duration(seconds: 1));
      expect(l.selected, isEmpty);

      l.tapKey(60);
      l.tapKey(63); // Not in the chord: wrong at once, selection cleared.
      expect(l.wrong, 1);
      expect(l.selected, isEmpty);
      expect(l.advanceCount, 1);
      expect(l.wrongOnCurrent, isTrue);
      async.elapse(const Duration(seconds: 1));
      // Untapping a note.
      l.tapKey(60);
      l.tapKey(60);
      expect(l.selected, isEmpty);
    });
  });

  test(
    'MIDI: correct when the notes match, wrong after a moment, release between',
    () {
      fakeAsync((async) {
        final l = onlyCMajor();
        l.midiNotesChanged({60});
        l.midiNotesChanged({60, 64});
        l.midiNotesChanged({60, 64, 67});
        expect(l.correct, 1);
        // Still held: nothing more counts.
        l.midiNotesChanged({60, 64, 67, 72});
        async.elapse(const Duration(seconds: 1));
        expect(l.wrong, 0);
        l.midiNotesChanged({});
        l.midiNotesChanged({60, 63, 67});
        async.elapse(const Duration(milliseconds: 100));
        expect(l.wrong, 0, reason: 'other fingers may still come');
        async.elapse(const Duration(milliseconds: 400));
        expect(l.wrong, 1);
      });
    },
  );

  test('move on wrong', () {
    final l = onlyCMajor(
      s: LessonSettings(
        roots: {0},
        qualities: {QualityGroup.major},
        moveOnWrong: true,
      ),
    );
    l.micDetection(
      const ChordDetection(
        chord: Chord(0, ChordQuality.minor),
        score: 90,
        matchesTarget: false,
      ),
    );
    expect(l.wrong, 1);
    expect(l.advanceCount, 1);
  });

  test('microphone attempts', () {
    final l = onlyCMajor();
    l.micDetection(
      const ChordDetection(
        chord: Chord(0, ChordQuality.major),
        score: 90,
        matchesTarget: true,
      ),
    );
    expect(l.correct, 1);
    expect(l.streak, 1);
  });

  group('hints', () {
    test('all octaves that fit, base octave first', () {
      final l = LessonController(
        module: LessonModule.chords,
        settings: LessonSettings(roots: {7}, qualities: {QualityGroup.major}),
      );
      final h = l.hints(low: 48, high: 79, middleC: 60);
      // G major: G4 B4 D5 in the base octave, G3 B3 D4 below (as in the screenshots).
      expect(h.where((m) => m.primary).map((m) => m.midi), [67, 71, 74]);
      expect(h.where((m) => !m.primary).map((m) => m.midi), [55, 59, 62]);
      expect(h.map((m) => m.label).take(3), ['G', 'B', 'D']);
    });
    test('base octave only, root only, none, only on wrong', () {
      final base = LessonSettings(roots: {7}, qualities: {QualityGroup.major});
      var l = LessonController(
        module: LessonModule.chords,
        settings: base.copyWith(hintsBaseOctaveOnly: true),
      );
      expect(l.hints(low: 48, high: 79, middleC: 60).length, 3);
      l = LessonController(
        module: LessonModule.chords,
        settings: base.copyWith(hints: HintMode.rootOnly),
      );
      expect(l.hints(low: 48, high: 79, middleC: 60).map((m) => m.midi), [
        67,
        55,
      ]);
      l = LessonController(
        module: LessonModule.chords,
        settings: base.copyWith(hints: HintMode.none),
      );
      expect(l.hints(low: 48, high: 79, middleC: 60), isEmpty);
      l = LessonController(
        module: LessonModule.chords,
        settings: base.copyWith(hints: HintMode.onWrong),
      );
      expect(l.hints(low: 48, high: 79, middleC: 60), isEmpty);
      l.micDetection(
        const ChordDetection(
          chord: Chord(0, ChordQuality.minor),
          score: 90,
          matchesTarget: false,
        ),
      );
      expect(l.hints(low: 48, high: 79, middleC: 60), isNotEmpty);
    });
    test('voicing moved to fit a small range', () {
      expect(
        LessonController.baseVoicing(
          const Chord(11, ChordQuality.major7),
          48,
          72,
          60,
        ),
        [59, 63, 66, 70],
      );
    });
  });

  test('settings survive a save and a reload', () {
    final s = LessonSettings(
      roots: {1, 3},
      qualities: {QualityGroup.suspended},
      hints: HintMode.onWrong,
      strict: true,
    );
    final back = LessonSettings.fromJson(s.toJson(), LessonSettings());
    expect(back.roots, {1, 3});
    expect(back.qualities, {QualityGroup.suspended});
    expect(back.hints, HintMode.onWrong);
    expect(back.strict, isTrue);
  });

  group('scales', () {
    LessonController cMajorScale({bool strict = false}) => LessonController(
      module: LessonModule.scales,
      settings: LessonSettings(
        roots: {0},
        scales: {ScaleType.major},
        scaleDirections: {ScaleDirection.up},
        strict: strict,
      ),
      random: math.Random(1),
    );

    test('played note by note; a wrong note asks the same note again', () {
      fakeAsync((async) {
        final l = cMajorScale();
        expect(l.current.scale, const Scale(0, ScaleType.major));
        l.tapKey(60);
        l.tapKey(62);
        expect(l.scaleStep, 2);
        l.tapKey(63); // E♭: wrong.
        expect(l.wrong, 1);
        expect(l.wrongNote, 63);
        expect(l.scaleStep, 2);
        async.elapse(const Duration(seconds: 1));
        expect(l.wrongNote, isNull);
        for (final n in [64, 65, 67, 69, 71, 72]) {
          l.tapKey(n);
        }
        expect(l.correct, 1);
        expect(l.advanceCount, 1);
        expect(l.scaleStep, 0);
      });
    });

    test('strict mode keeps the octave the scale started in', () {
      final l = cMajorScale(strict: true);
      l.tapKey(60);
      l.tapKey(74); // D, an octave too high.
      expect(l.wrong, 1);
      expect(l.scaleStep, 1);
      l.tapKey(62);
      expect(l.scaleStep, 2);
    });

    test('microphone notes: the octave is not checked', () {
      final l = cMajorScale(strict: true);
      l.micNote(48);
      l.micNote(74);
      expect(l.scaleStep, 2);
      expect(l.wrong, 0);
    });

    test('hints: the notes still to play, the next one strong', () {
      final l = cMajorScale();
      l.tapKey(60);
      final hints = l.hints(low: 48, high: 84, middleC: 60);
      expect(hints.first.midi, 62);
      expect(hints.first.primary, isTrue);
      expect(hints.skip(1).every((h) => !h.primary), isTrue);
      expect(hints.map((h) => h.midi), isNot(contains(60)));
    });
  });

  test('slash chords: asks for the chosen basses; the bass must be lowest', () {
    final l = LessonController(
      module: LessonModule.slashChords,
      settings: LessonSettings(
        roots: {7},
        qualities: {QualityGroup.major},
        slashBasses: {SlashBass.fourth},
      ),
      random: math.Random(1),
    );
    expect(l.current.chord, SlashBass.fourth.chord(7, ChordQuality.major));
    l.midiNotesChanged({55, 59, 60, 62});
    expect(l.correct, 0);
    l.midiNotesChanged({});
    l.midiNotesChanged({48, 55, 59, 62});
    expect(l.correct, 1);
  });
}
