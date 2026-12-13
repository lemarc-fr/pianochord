// ignore_for_file: avoid_print
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:pianochord/audio/chord_analyzer.dart';
import 'package:pianochord/music/chords.dart';

import 'audio_fixtures.dart';

/// Voicings a learner plays: close position from a bass note in several octaves and
/// inversions, sometimes with the root doubled below.
List<List<int>> voicings(Chord chord, math.Random rnd) {
  final result = <List<int>>[];
  for (final low in [48, 55, 60, 64]) {
    for (var inv = 0; inv < chord.size; inv++) {
      final c = Chord(chord.root, chord.quality, inv);
      result.add(c.voicingFrom(low));
    }
  }
  // Left hand root + right hand chord.
  final rh = chord.voicingFrom(60);
  result.add([rh.first - 12, ...rh]);
  result.shuffle(rnd);
  return result.take(6).toList();
}

void main() {
  final analyzer = ChordAnalyzer(sampleRate: testSampleRate);

  ChordAnalysis analyzeAt(List<int> notes, int seed, {double at = 0.12}) {
    final audio = playedChord(notes, seed: seed);
    return analyzer.analyze(window(audio, at, analyzer.fftSize));
  }

  test('recognizes every chord quality on every root', () {
    final rnd = math.Random(42);
    var total = 0, top1 = 0, passing = 0;
    final failures = <String>[];
    for (final quality in ChordQuality.values) {
      for (var root = 0; root < 12; root++) {
        final chord = Chord(root, quality);
        for (final notes in voicings(chord, rnd)) {
          total++;
          final a = analyzeAt(notes, total);
          final ranked = rankChords(a.chroma, bassPitchClass: a.bassPitchClass);
          final best = ranked.first;
          final score = chordScore(a.chroma, chord.pitchClasses);
          final ok = best.chord.samePitchClasses(chord);
          if (ok) top1++;
          if (ok && score >= 65) passing++;
          if (!ok || score < 65) {
            failures.add(
              '$chord $notes → $ranked target=${score.toStringAsFixed(0)} '
              'notes=${a.notes.map((n) => '${n.midi}:${n.strength.toStringAsFixed(2)}').join(' ')}',
            );
          }
        }
      }
    }
    print(
      'top-1 ${(100 * top1 / total).toStringAsFixed(1)} %, '
      'recognized (score ≥ 65) ${(100 * passing / total).toStringAsFixed(1)} % of $total',
    );
    for (final f in failures.take(40)) {
      print(f);
    }
    expect(top1 / total, greaterThan(0.95));
    expect(passing / total, greaterThan(0.93));
  });

  test('single notes and two-note intervals do not pass the default score', () {
    var total = 0, falsePass = 0;
    final failures = <String>[];
    for (var midi = 45; midi <= 81; midi++) {
      for (final extra in [null, 3, 4, 7, 12]) {
        total++;
        final notes = [midi, if (extra != null) midi + extra];
        final a = analyzeAt(notes, 1000 + total);
        final best = rankChords(
          a.chroma,
          bassPitchClass: a.bassPitchClass,
        ).first;
        if (best.score >= 65) {
          falsePass++;
          failures.add(
            '$notes → $best '
            'notes=${a.notes.map((n) => '${n.midi}:${n.strength.toStringAsFixed(2)}').join(' ')}',
          );
        }
      }
    }
    print('false chords: $falsePass of $total');
    for (final f in failures.take(30)) {
      print(f);
    }
    expect(falsePass / total, lessThan(0.05));
  });

  test('silence and noise give no chord', () {
    final quiet = List<double>.generate(
      analyzer.fftSize,
      (i) => 0.0005 * math.sin(i * 0.37) * ((i * 7919) % 13 - 6) / 6,
    );
    final a = analyzer.analyze(quiet, gateDb: -50);
    expect(a.notes, isEmpty);
    expect(rankChords(a.chroma).first.score, 0);
  });

  test('a chord heard later in its decay is still recognized', () {
    final chord = const Chord(7, ChordQuality.major); // G B D
    var ok = 0;
    for (var seed = 0; seed < 10; seed++) {
      final a = analyzeAt(chord.voicingFrom(55), seed, at: 0.6);
      final best = rankChords(a.chroma, bassPitchClass: a.bassPitchClass).first;
      if (best.chord.samePitchClasses(chord) && best.score >= 65) ok++;
    }
    expect(ok, greaterThanOrEqualTo(9));
  });
}
