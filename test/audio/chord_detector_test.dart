import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pianochord/audio/chord_detector.dart';
import 'package:pianochord/audio/piano_synth.dart';
import 'package:pianochord/audio/recognition_pipeline.dart';
import 'package:pianochord/music/chords.dart';

import 'audio_fixtures.dart';

/// A chord struck at [start] seconds and released (dampers) after [hold] seconds.
typedef Strike = ({
  double start,
  double hold,
  List<int> notes,
  double velocity,
});

Strike strike(
  double start,
  double hold,
  List<int> notes, {
  double velocity = 0.5,
}) => (start: start, hold: hold, notes: notes, velocity: velocity);

Float64List performance(double length, List<Strike> strikes, {int seed = 0}) {
  final rnd = math.Random(seed);
  final synth = PianoSynth(sampleRate: testSampleRate);
  final out = Float64List((length * testSampleRate).round());
  for (final s in strikes) {
    final part = Float64List((s.hold * testSampleRate).round());
    for (final n in s.notes) {
      synth.addNote(
        part,
        n,
        velocity: s.velocity * (0.8 + rnd.nextDouble() * 0.4),
        start: rnd.nextDouble() * 0.015,
        random: rnd,
      );
    }
    // Dampers: 60 ms fade-out.
    final fade = (0.06 * testSampleRate).round();
    for (var i = 0; i < fade && i < part.length; i++) {
      part[part.length - 1 - i] *= i / fade;
    }
    final offset = (s.start * testSampleRate).round();
    for (var i = 0; i < part.length && offset + i < out.length; i++) {
      out[offset + i] += part[i];
    }
  }
  return phoneMic(out, noiseDb: -62, seed: seed);
}

List<ChordDetection> listen(
  Float64List audio, {
  Chord? target,
  double gateDb = -45,
}) {
  final pipeline = RecognitionPipeline(
    sampleRate: testSampleRate,
    detector: ChordDetector(gateDb: gateDb)..target = target,
  );
  final result = <ChordDetection>[];
  for (var i = 0; i < audio.length; i += 1024) {
    result.addAll(
      pipeline.addSamples(audio.sublist(i, math.min(audio.length, i + 1024))),
    );
  }
  return result;
}

void main() {
  const cMajor = Chord(0, ChordQuality.major);
  final cNotes = cMajor.voicingFrom(60);

  test('silence gives nothing', () {
    expect(listen(performance(2, [])), isEmpty);
  });

  test('a held chord counts once', () {
    final d = listen(performance(4, [strike(0.3, 3.2, cNotes)]));
    expect(d, hasLength(1));
    expect(d.single.chord.samePitchClasses(cMajor), isTrue);
    expect(d.single.score, greaterThanOrEqualTo(65));
  });

  test('released and played again counts twice', () {
    final d = listen(
      performance(3, [strike(0.3, 0.9, cNotes), strike(1.6, 0.9, cNotes)]),
    );
    expect(d, hasLength(2));
    expect(d.every((x) => x.chord.samePitchClasses(cMajor)), isTrue);
  });

  test('struck again without releasing counts twice', () {
    final d = listen(
      performance(3.5, [
        strike(0.3, 3.0, cNotes, velocity: 0.35),
        strike(1.8, 1.5, cNotes, velocity: 0.7),
      ]),
    );
    expect(d, hasLength(2));
  });

  test('a sequence of different chords', () {
    const g = Chord(7, ChordQuality.major);
    const am = Chord(9, ChordQuality.minor);
    const f = Chord(5, ChordQuality.major);
    final d = listen(
      performance(5, [
        strike(0.2, 0.9, cMajor.voicingFrom(60)),
        strike(1.3, 0.9, g.voicingFrom(55)),
        strike(2.4, 0.9, am.voicingFrom(57)),
        strike(3.5, 0.9, f.voicingFrom(53)),
      ], seed: 3),
    );
    expect(d.map((x) => x.chord.toString()), ['C', 'G', 'Am', 'F']);
  });

  test('target chord: right and wrong attempts', () {
    const g = Chord(7, ChordQuality.major);
    const em = Chord(4, ChordQuality.minor);
    final right = listen(
      performance(2, [strike(0.3, 1.2, g.voicingFrom(55))]),
      target: g,
    );
    expect(right, hasLength(1));
    expect(right.single.matchesTarget, isTrue);

    final wrong = listen(
      performance(2, [strike(0.3, 1.2, em.voicingFrom(52))]),
      target: g,
    );
    expect(wrong, hasLength(1));
    expect(wrong.single.matchesTarget, isFalse);
    expect(wrong.single.chord.samePitchClasses(em), isTrue);
  });

  test('sounds below the gate are ignored', () {
    final d = listen(
      performance(2, [strike(0.3, 1.2, cNotes, velocity: 0.01)]),
    );
    expect(d, isEmpty);
  });

  test('a single note is not a chord', () {
    final d = listen(
      performance(2, [
        strike(0.3, 1.2, [60]),
      ]),
    );
    expect(d, isEmpty);
  });
}
