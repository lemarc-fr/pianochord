/// Scales: their notes, the order they are played in and how they are spelled.
library;

import 'chords.dart';
import 'notes.dart';

/// Every scale the Scales lesson can ask for.
enum ScaleType {
  major([0, 2, 4, 5, 7, 9, 11], 0),
  naturalMinor([0, 2, 3, 5, 7, 8, 10], 3),
  harmonicMinor([0, 2, 3, 5, 7, 8, 11], 3),
  melodicMinor([0, 2, 3, 5, 7, 9, 11], 3),
  majorPentatonic([0, 2, 4, 7, 9], 0),
  minorPentatonic([0, 3, 5, 7, 10], 3),
  blues([0, 3, 5, 6, 7, 10], 3),
  chromatic([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11], null),
  dorian([0, 2, 3, 5, 7, 9, 10], 10),
  phrygian([0, 1, 3, 5, 7, 8, 10], 8),
  lydian([0, 2, 4, 6, 7, 9, 11], 7),
  mixolydian([0, 2, 4, 5, 7, 9, 10], 5),
  locrian([0, 1, 3, 5, 6, 8, 10], 1);

  const ScaleType(this.intervals, this.relativeMajor);

  /// Semitones above the tonic, within one octave.
  final List<int> intervals;

  /// Semitones from the tonic to the major key whose signature names its notes
  /// (A minor and D dorian are written like C major). Null: chromatic, named with the
  /// player's preferred accidentals.
  final int? relativeMajor;
}

/// Which way a scale is played.
enum ScaleDirection { up, down, upDown }

/// A scale to play: tonic, type and direction, over one octave.
class Scale {
  const Scale(this.root, this.type, [this.direction = ScaleDirection.up])
    : assert(root >= 0 && root < 12);

  /// Pitch class of the tonic (0 = C … 11 = B).
  final int root;
  final ScaleType type;
  final ScaleDirection direction;

  /// Semitones above the lower tonic of each note, in the order they are played.
  /// C major up → [0, 2, 4, 5, 7, 9, 11, 12]; down → [12, 11, … 0].
  List<int> get offsets {
    final up = [...type.intervals, 12];
    return switch (direction) {
      ScaleDirection.up => up,
      ScaleDirection.down => up.reversed.toList(),
      ScaleDirection.upDown => [...up, ...up.reversed.skip(1)],
    };
  }

  /// Number of notes to play.
  int get length => offsets.length;

  /// Pitch class of the note at [step] (0 = first note played).
  int pitchClassAt(int step) => (root + offsets[step]) % 12;

  Set<int> get pitchClasses => {
    for (final i in type.intervals) (root + i) % 12,
  };

  /// Pitch class of the major key whose signature names the notes, if any.
  int? get key =>
      type.relativeMajor == null ? null : (root + type.relativeMajor!) % 12;

  /// How the notes are named: by the key signature, else as [preferred].
  Accidentals spelling(Accidentals preferred) =>
      key == null ? preferred : spellingForKey(key!, preferred);

  /// The triad on the tonic: minor when the scale has a minor third.
  Chord get tonicChord => Chord(
    root,
    type.intervals.contains(4) || !type.intervals.contains(3)
        ? ChordQuality.major
        : ChordQuality.minor,
  );

  /// MIDI notes in playing order, with the lower tonic at [tonicMidi].
  List<int> notesFrom(int tonicMidi) => [
    for (final o in offsets) tonicMidi + o,
  ];

  @override
  bool operator ==(Object other) =>
      other is Scale &&
      other.root == root &&
      other.type == type &&
      other.direction == direction;

  @override
  int get hashCode => Object.hash(root, type, direction);

  @override
  String toString() =>
      '${pitchClassName(root, Accidentals.sharps)} ${type.name} '
      '${direction.name}';
}
