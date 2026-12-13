/// Common chord progressions, written with roman numerals in a major key.
library;

import 'chords.dart';

/// A chord of a major key: scale degree (0 = I … 6 = vii) and its triad / seventh.
class Degree {
  const Degree(this.numeral, this.semitones, this.triad, this.seventh);

  final String numeral;

  /// Root above the key's tonic.
  final int semitones;
  final ChordQuality triad;
  final ChordQuality seventh;

  Chord chordIn(int key, {bool sevenths = false}) =>
      Chord((key + semitones) % 12, sevenths ? seventh : triad);

  String label({bool sevenths = false}) => sevenths
      ? '$numeral${switch (seventh) {
          ChordQuality.major7 => 'maj7',
          ChordQuality.halfDiminished7 => 'ø7',
          _ => '7',
        }}'
      : numeral;
}

const _degrees = [
  Degree('I', 0, ChordQuality.major, ChordQuality.major7),
  Degree('ii', 2, ChordQuality.minor, ChordQuality.minor7),
  Degree('iii', 4, ChordQuality.minor, ChordQuality.minor7),
  Degree('IV', 5, ChordQuality.major, ChordQuality.major7),
  Degree('V', 7, ChordQuality.major, ChordQuality.dominant7),
  Degree('vi', 9, ChordQuality.minor, ChordQuality.minor7),
  Degree('vii°', 11, ChordQuality.diminished, ChordQuality.halfDiminished7),
];

enum Progression {
  oneFourFive([0, 3, 4, 0]),
  pop([0, 4, 5, 3]),
  twoFiveOne([1, 4, 0]),
  fifties([0, 5, 3, 4]),
  sensitive([5, 3, 0, 4]),
  circle([5, 1, 4, 0]);

  const Progression(this.steps);

  /// Scale degrees (0 = I).
  final List<int> steps;

  List<Degree> get degrees => [for (final s in steps) _degrees[s]];

  /// "I–V–vi–IV".
  String get numerals => [for (final d in degrees) d.numeral].join('–');
}
