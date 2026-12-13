/// Note names and keyboard helpers.
library;

import 'dart:math' as math;

/// How black keys are named: C# or D♭.
enum Accidentals { sharps, flats }

const _sharpNames = [
  'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B', //
];
const _flatNames = [
  'C', 'D♭', 'D', 'E♭', 'E', 'F', 'G♭', 'G', 'A♭', 'A', 'B♭', 'B', //
];

/// Pitch classes of the black keys (C# D# F# G# A#).
const blackPitchClasses = {1, 3, 6, 8, 10};

/// Pitch classes of the white keys, in keyboard order.
const whitePitchClasses = [0, 2, 4, 5, 7, 9, 11];

/// Name of a pitch class (0 = C … 11 = B).
String pitchClassName(int pitchClass, Accidentals accidentals) {
  final pc = pitchClass % 12;
  return accidentals == Accidentals.sharps ? _sharpNames[pc] : _flatNames[pc];
}

/// Scientific name of a MIDI note: 60 → C4.
String noteName(int midi, [Accidentals accidentals = Accidentals.sharps]) =>
    '${pitchClassName(midi, accidentals)}${midi ~/ 12 - 1}';

/// Accidentals of a major key's signature: F, B♭, E♭, A♭, D♭ use flats; C, G, D, A,
/// E, B use sharps; F#/G♭ follows [preferred].
Accidentals spellingForKey(int key, Accidentals preferred) =>
    switch (key % 12) {
      1 || 3 || 5 || 8 || 10 => Accidentals.flats,
      6 => preferred,
      _ => Accidentals.sharps,
    };

bool isBlackKey(int midi) => blackPitchClasses.contains(midi % 12);

/// Frequency in Hz of a MIDI note (A4 = 69 = 440 Hz).
double midiToFrequency(num midi) => 440.0 * math.pow(2, (midi - 69) / 12.0);

/// MIDI note number (fractional) of a frequency in Hz.
double frequencyToMidi(double hz) => 69 + 12 * math.log(hz / 440.0) / math.ln2;
