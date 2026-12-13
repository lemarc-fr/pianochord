/// Slash chords: a chord over a chosen bass note (G/C, F/G, Am/G).
library;

import 'chords.dart';

/// The bass notes the Slash Chords lesson can ask for, counted from the chord's root.
/// [third] and [fifth] are the chord's own third and fifth (an inversion: C/E); the
/// others are usually not chord tones (F/G, G/C, D/B, C/B♭).
enum SlashBass {
  third(null),
  fifth(null),
  second(2),
  fourth(5),
  sixth(9),
  flatSeventh(10);

  const SlashBass(this.semitones);

  /// Semitones above the root; null for the chord's own third and fifth.
  final int? semitones;

  /// Pitch class of this bass under [quality] on [root].
  int pitchClass(int root, ChordQuality quality) => switch (this) {
    SlashBass.third => (root + quality.intervals[1]) % 12,
    SlashBass.fifth => (root + quality.intervals[2]) % 12,
    _ => (root + semitones!) % 12,
  };

  /// [quality] on [root] over this bass.
  Chord chord(int root, ChordQuality quality) =>
      Chord.withBass(root, quality, pitchClass(root, quality));
}
