import 'package:flutter_test/flutter_test.dart';
import 'package:pianochord/music/chords.dart';
import 'package:pianochord/music/notes.dart';
import 'package:pianochord/music/progressions.dart';
import 'package:pianochord/music/scales.dart';
import 'package:pianochord/music/slash_chords.dart';

void main() {
  test('note names', () {
    expect(noteName(60), 'C4');
    expect(noteName(61), 'C#4');
    expect(noteName(61, Accidentals.flats), 'D♭4');
    expect(noteName(21), 'A0');
    expect(midiToFrequency(69), closeTo(440, 1e-9));
    expect(frequencyToMidi(261.6256), closeTo(60, 1e-3));
  });

  test('chord symbols, tones and inversions', () {
    const c = Chord(0, ChordQuality.major);
    expect(c.symbol(Accidentals.sharps), 'C');
    expect(c.tones, [0, 4, 7]);
    expect(
      const Chord(10, ChordQuality.halfDiminished7).symbol(Accidentals.flats),
      'B♭m7♭5',
    );
    expect(
      const Chord(6, ChordQuality.minor7).symbol(Accidentals.sharps),
      'F#m7',
    );
    expect(
      const Chord(0, ChordQuality.major, 1).symbol(Accidentals.sharps),
      'C/E',
    );
    expect(const Chord(0, ChordQuality.major, 1).voicingOffsets, [0, 3, 8]);
    expect(const Chord(0, ChordQuality.major, 2).voicingOffsets, [0, 5, 9]);
    expect(const Chord(7, ChordQuality.dominant7, 3).voicingOffsets, [
      0,
      2,
      6,
      9,
    ]);
    expect(const Chord(7, ChordQuality.major).voicingFrom(60), [67, 71, 74]);
    expect(const Chord(0, ChordQuality.major, 1).voicingFrom(60), [64, 67, 72]);
  });

  test('same notes, different names', () {
    expect(
      const Chord(
        0,
        ChordQuality.augmented,
      ).samePitchClasses(const Chord(4, ChordQuality.augmented)),
      isTrue,
    );
    expect(
      const Chord(
        0,
        ChordQuality.sus2,
      ).samePitchClasses(const Chord(7, ChordQuality.sus4)),
      isTrue,
    );
    expect(
      const Chord(
        0,
        ChordQuality.major,
      ).samePitchClasses(const Chord(0, ChordQuality.minor)),
      isFalse,
    );
  });

  group('checking played notes', () {
    const c = Chord(0, ChordQuality.major);
    test('any voicing, any octave, doubled notes', () {
      const check = ChordCheck();
      expect(check.matches(c, [60, 64, 67]), isTrue);
      expect(check.matches(c, [52, 60, 67, 72]), isTrue);
      expect(check.matches(c, [60, 64]), isFalse);
      expect(check.matches(c, [60, 63, 67]), isFalse);
      expect(check.matches(c, [60, 64, 67, 71]), isFalse);
    });
    test('strict: exact close voicing', () {
      const check = ChordCheck(strict: true);
      expect(check.matches(c, [48, 52, 55]), isTrue);
      expect(check.matches(c, [52, 55, 60]), isFalse);
      expect(check.matches(c, [48, 55, 64]), isFalse);
      expect(check.matches(c, [48, 52, 55, 60]), isFalse);
      expect(
        check.matches(const Chord(0, ChordQuality.major, 1), [52, 55, 60]),
        isTrue,
      );
    });
    test('inversions: the bass must match', () {
      const check = ChordCheck(checkBass: true);
      const firstInv = Chord(0, ChordQuality.major, 1);
      expect(check.matches(firstInv, [52, 55, 60]), isTrue);
      expect(check.matches(firstInv, [40, 55, 60, 64]), isTrue);
      expect(check.matches(firstInv, [48, 52, 55]), isFalse);
    });
  });

  test('progressions are spelled in their key', () {
    expect(spellingForKey(5, Accidentals.sharps), Accidentals.flats);
    expect(spellingForKey(2, Accidentals.flats), Accidentals.sharps);
    expect(spellingForKey(6, Accidentals.flats), Accidentals.flats);
    final f = [for (final d in Progression.oneFourFive.degrees) d.chordIn(5)];
    expect(f.map((c) => c.symbol(spellingForKey(5, Accidentals.sharps))), [
      'F',
      'B♭',
      'C',
      'F',
    ]);
  });

  test('progressions', () {
    final chords = [for (final d in Progression.pop.degrees) d.chordIn(7)];
    expect(chords.map((c) => c.symbol(Accidentals.sharps)), [
      'G',
      'D',
      'Em',
      'C',
    ]);
    expect(Progression.twoFiveOne.numerals, 'ii–V–I');
    final sevenths = [
      for (final d in Progression.twoFiveOne.degrees)
        d.chordIn(0, sevenths: true),
    ];
    expect(sevenths.map((c) => c.toString()), ['Dm7', 'G7', 'Cmaj7']);
  });

  test('slash chords: bass outside the chord, or an inversion', () {
    final gOverC = SlashBass.fourth.chord(7, ChordQuality.major);
    expect(gOverC.symbol(Accidentals.sharps), 'G/C');
    expect(gOverC.bass, 0);
    expect(gOverC.noteCount, 4);
    expect(gOverC.voicingFrom(48), [48, 55, 59, 62]);
    const check = ChordCheck(checkBass: true);
    expect(check.matches(gOverC, [48, 55, 59, 62]), isTrue);
    expect(check.matches(gOverC, [55, 59, 62]), isFalse); // No bass.
    expect(check.matches(gOverC, [55, 59, 60, 62]), isFalse); // C not lowest.
    // The chord's own third is an inversion: C/E.
    final cOverE = SlashBass.third.chord(0, ChordQuality.major);
    expect(cOverE, const Chord(0, ChordQuality.major, 1));
    expect(
      SlashBass.flatSeventh
          .chord(0, ChordQuality.major)
          .symbol(Accidentals.flats),
      'C/B♭',
    );
  });

  test('scales: notes in playing order, spelled by key signature', () {
    const up = Scale(0, ScaleType.major);
    expect(up.notesFrom(60), [60, 62, 64, 65, 67, 69, 71, 72]);
    const down = Scale(9, ScaleType.naturalMinor, ScaleDirection.down);
    expect(down.offsets.first, 12);
    expect(down.offsets.last, 0);
    expect(down.key, 0); // A minor is written like C major.
    const both = Scale(0, ScaleType.majorPentatonic, ScaleDirection.upDown);
    expect(both.offsets, [0, 2, 4, 7, 9, 12, 9, 7, 4, 2, 0]);
    expect(
      const Scale(5, ScaleType.major).spelling(Accidentals.sharps),
      Accidentals.flats,
    ); // F major has a B♭.
    expect(const Scale(0, ScaleType.chromatic).length, 13);
    expect(
      const Scale(2, ScaleType.dorian).tonicChord.quality,
      ChordQuality.minor,
    );
  });
}
