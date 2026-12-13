/// Chords: qualities, inversions, names, voicings and how played notes are checked.
library;

import 'notes.dart';

/// Every chord quality the app knows. The microphone recognizer compares the sound
/// with all of them, even those not chosen in the lesson settings.
enum ChordQuality {
  major([0, 4, 7], ''),
  minor([0, 3, 7], 'm'),
  diminished([0, 3, 6], 'dim'),
  augmented([0, 4, 8], 'aug'),
  sus2([0, 2, 7], 'sus2'),
  sus4([0, 5, 7], 'sus4'),
  dominant7([0, 4, 7, 10], '7'),
  major7([0, 4, 7, 11], 'maj7'),
  minor7([0, 3, 7, 10], 'm7'),
  halfDiminished7([0, 3, 6, 10], 'm7♭5'),
  diminished7([0, 3, 6, 9], 'dim7');

  const ChordQuality(this.intervals, this.suffix);

  /// Semitones above the root, in root position.
  final List<int> intervals;

  /// Written after the root name: C + "m7" → "Cm7".
  final String suffix;

  int get size => intervals.length;
}

/// The groups shown as chips in the lesson settings. "Suspended" covers sus2 and sus4.
enum QualityGroup {
  major([ChordQuality.major]),
  major7([ChordQuality.major7]),
  minor([ChordQuality.minor]),
  diminished([ChordQuality.diminished]),
  augmented([ChordQuality.augmented]),
  suspended([ChordQuality.sus2, ChordQuality.sus4]),
  seventh([ChordQuality.dominant7]),
  minor7([ChordQuality.minor7]),
  halfDiminished([ChordQuality.halfDiminished7]),
  diminished7([ChordQuality.diminished7]);

  const QualityGroup(this.qualities);

  final List<ChordQuality> qualities;
}

/// A chord to play: root, quality and inversion (0 = root position).
class Chord {
  const Chord(this.root, this.quality, [this.inversion = 0])
    : assert(root >= 0 && root < 12);

  /// Pitch class of the root (0 = C … 11 = B).
  final int root;
  final ChordQuality quality;

  /// 0 = root position, 1 = first inversion (third in the bass), 2, 3 (seventh chords).
  final int inversion;

  int get size => quality.size;

  /// Pitch classes of the chord tones, in root-position order.
  List<int> get tones => [for (final i in quality.intervals) (root + i) % 12];

  Set<int> get pitchClasses => tones.toSet();

  /// Pitch class of the lowest note for this inversion.
  int get bass => tones[inversion % size];

  /// Semitone offsets above the bass for the close-position voicing of this inversion.
  /// C major, first inversion → [0, 3, 8] (E G C).
  List<int> get voicingOffsets {
    final iv = quality.intervals;
    final k = inversion % size;
    final rotated = [
      for (var j = 0; j < size; j++)
        j + k < size ? iv[j + k] : iv[j + k - size] + 12,
    ];
    return [for (final x in rotated) x - rotated.first];
  }

  /// Close-position voicing with the bass on the first [bass] note at or above [lowest].
  List<int> voicingFrom(int lowest) {
    final bassMidi = lowest + ((bass - lowest) % 12 + 12) % 12;
    return [for (final o in voicingOffsets) bassMidi + o];
  }

  /// Chord symbol: "C", "F#m7", "B♭maj7"; inversions as slash chords: "C/E".
  String symbol(Accidentals accidentals, {bool showInversion = true}) {
    final base = '${pitchClassName(root, accidentals)}${quality.suffix}';
    if (!showInversion || inversion == 0) return base;
    return '$base/${pitchClassName(bass, accidentals)}';
  }

  /// Letter shown on the keyboard for a chord tone.
  String toneName(int pitchClass, Accidentals accidentals) =>
      pitchClassName(pitchClass, accidentals);

  /// Same notes regardless of naming: C aug = E aug, Csus2 = Gsus4.
  bool samePitchClasses(Chord other) =>
      pitchClasses.length == other.pitchClasses.length &&
      pitchClasses.containsAll(other.pitchClasses);

  @override
  bool operator ==(Object other) =>
      other is Chord &&
      other.root == root &&
      other.quality == quality &&
      other.inversion == inversion;

  @override
  int get hashCode => Object.hash(root, quality, inversion);

  @override
  String toString() => symbol(Accidentals.sharps);
}

/// All root-position chords, used by the microphone recognizer.
final List<Chord> chordVocabulary = [
  for (final q in ChordQuality.values)
    for (var r = 0; r < 12; r++) Chord(r, q),
];

/// How notes played on a MIDI or on-screen keyboard are checked against the target.
class ChordCheck {
  const ChordCheck({this.strict = false, this.checkBass = false});

  /// Strict: the exact close-position voicing of the target inversion, nothing doubled.
  final bool strict;

  /// The lowest note must be the bass of the target inversion (Inversions lesson).
  final bool checkBass;

  bool matches(Chord target, Iterable<int> played) {
    final notes = played.toSet().toList()..sort();
    if (notes.isEmpty) return false;
    final pcs = notes.map((n) => n % 12).toSet();
    if (pcs.length != target.pitchClasses.length ||
        !pcs.containsAll(target.pitchClasses)) {
      return false;
    }
    if ((checkBass || strict) && notes.first % 12 != target.bass) return false;
    if (strict) {
      final offsets = target.voicingOffsets;
      if (notes.length != offsets.length) return false;
      for (var i = 0; i < notes.length; i++) {
        if (notes[i] - notes.first != offsets[i]) return false;
      }
    }
    return true;
  }
}
