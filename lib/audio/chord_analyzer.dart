/// Recognizes the notes and chord in one window of microphone audio.
///
/// 1. Hann window + FFT, then the spectral peaks (with parabolic interpolation).
/// 2. Notes: for every candidate note, the sum of the peaks found at its partials
///    (piano partials are slightly sharp: inharmonicity). The strongest note is kept,
///    its partials are removed from the peaks, and so on (iterative cancellation).
///    This keeps the 3rd and 5th partials of a single note from looking like a chord.
/// 3. Pitch-class profile (chroma) of the notes found, compared with every chord.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../music/chords.dart';
import 'fft.dart';

/// A note heard in the window.
class NoteEstimate {
  const NoteEstimate(this.midi, this.strength);

  final int midi;

  /// Relative strength (the strongest note of the window is 1).
  final double strength;

  @override
  String toString() => 'NoteEstimate($midi, ${strength.toStringAsFixed(2)})';
}

/// A chord and how well the sound matches it (0–100).
class ChordCandidate {
  const ChordCandidate(this.chord, this.score);

  final Chord chord;
  final double score;

  @override
  String toString() => '$chord ${score.toStringAsFixed(0)}';
}

/// Result for one audio window.
class ChordAnalysis {
  ChordAnalysis({
    required this.levelDb,
    required this.notes,
    required this.chroma,
  });

  /// Silence: no notes, empty chroma.
  factory ChordAnalysis.silent(double levelDb) =>
      ChordAnalysis(levelDb: levelDb, notes: const [], chroma: Float64List(12));

  /// Loudness of the most recent audio, in dB relative to full scale.
  final double levelDb;

  /// Notes heard, strongest first.
  final List<NoteEstimate> notes;

  /// Strength of each pitch class (0 = C), from [notes].
  final Float64List chroma;

  /// Pitch class of the lowest clearly heard note, used to name chords whose notes
  /// can be named several ways (C aug = E aug).
  int? get bassPitchClass {
    NoteEstimate? low;
    for (final n in notes) {
      if (n.strength < 0.3) continue;
      if (low == null || n.midi < low.midi) low = n;
    }
    return low == null ? null : low.midi % 12;
  }
}

/// Score 0–100 of a pitch-class profile against a set of pitch classes.
///
/// Cosine similarity between the (compressed) profile and the chord's notes, scaled so
/// that the exact notes give 100, a triad missing one note about 60, and a single
/// note about 0.
double chordScore(List<double> chroma, Set<int> pitchClasses) {
  var dot = 0.0, norm = 0.0;
  for (var pc = 0; pc < 12; pc++) {
    final v = math.sqrt(math.max(0.0, chroma[pc]));
    norm += v * v;
    if (pitchClasses.contains(pc)) dot += v;
  }
  if (norm <= 0 || pitchClasses.isEmpty) return 0;
  final cos = dot / (math.sqrt(norm) * math.sqrt(pitchClasses.length));
  return ((cos - _scoreFloor) / (1 - _scoreFloor)).clamp(0.0, 1.0) * 100;
}

const _scoreFloor = 0.55;

/// The best-matching chords, one per set of notes, best first.
List<ChordCandidate> rankChords(
  List<double> chroma, {
  int? bassPitchClass,
  int limit = 3,
}) {
  final best = <int, ChordCandidate>{};
  for (final chord in chordVocabulary) {
    final pcs = chord.pitchClasses;
    final key = pcs.fold<int>(0, (m, pc) => m | (1 << pc));
    final score = chordScore(chroma, pcs);
    final current = best[key];
    if (current == null) {
      best[key] = ChordCandidate(chord, score);
    } else if (bassPitchClass != null &&
        chord.root == bassPitchClass &&
        current.chord.root != bassPitchClass) {
      // Same notes, better name: the one whose root is in the bass.
      best[key] = ChordCandidate(chord, score);
    }
  }
  final list = best.values.toList()..sort((a, b) => b.score.compareTo(a.score));
  return list.take(limit).toList();
}

/// Tuning of the analysis. The defaults are checked by test/audio/.
class AnalyzerConfig {
  const AnalyzerConfig({
    this.minFrequency = 50,
    this.maxFrequency = 5000,
    this.lowestNote = 36,
    this.highestNote = 96,
    this.peakProminenceDb = 8,
    this.peakRangeDb = 60,
    this.maxPeaks = 80,
    this.maxPartials = 12,
    this.inharmonicity = 0.0004,
    this.amplitudeExponent = 0.6,
    this.partialWeightExponent = 0.6,
    this.maxNotes = 6,
    this.minRelativeSalience = 0.25,
    this.fundamentalRequiredAbove = 90,
  });

  final double minFrequency;
  final double maxFrequency;

  /// Candidate notes (MIDI numbers).
  final int lowestNote;
  final int highestNote;

  /// A peak must stand this far above the local spectrum level.
  final double peakProminenceDb;

  /// Peaks more than this below the strongest one are ignored.
  final double peakRangeDb;
  final int maxPeaks;
  final int maxPartials;

  /// Piano string stiffness: partial h is at h·f0·√(1 + B·h²).
  final double inharmonicity;

  /// Partial magnitudes are raised to this power in a note's salience (compression).
  final double amplitudeExponent;

  /// Partial h counts 1 / h^this in a note's salience.
  final double partialWeightExponent;
  final int maxNotes;

  /// A further note is kept if its salience is at least this fraction of the first.
  final double minRelativeSalience;

  /// Above this fundamental frequency (Hz) a note's first partial must be present;
  /// below it the second is enough (phone microphones barely pick up deep bass).
  final double fundamentalRequiredAbove;
}

class _Peak {
  _Peak(this.frequency, this.amplitude);

  final double frequency;
  final double amplitude;
  double residual = 0;
}

class ChordAnalyzer {
  ChordAnalyzer({
    required this.sampleRate,
    int? fftSize,
    this.config = const AnalyzerConfig(),
  }) : fftSize = fftSize ?? defaultFftSize(sampleRate),
       _fft = Fft(fftSize ?? defaultFftSize(sampleRate)) {
    final n = this.fftSize;
    _window = Float64List(n);
    for (var i = 0; i < n; i++) {
      _window[i] = 0.5 - 0.5 * math.cos(2 * math.pi * i / (n - 1));
    }
    _re = Float64List(n);
    _im = Float64List(n);
    _logMag = Float64List(n ~/ 2 + 1);
    _prefix = Float64List(n ~/ 2 + 2);
    for (var m = config.lowestNote; m <= config.highestNote; m++) {
      _noteFrequencies.add(440.0 * math.pow(2, (m - 69) / 12.0));
    }
  }

  /// About 170–190 ms of audio: enough to separate neighbouring bass notes.
  static int defaultFftSize(int sampleRate) => sampleRate > 24000 ? 8192 : 4096;

  final int sampleRate;
  final int fftSize;
  final AnalyzerConfig config;
  final Fft _fft;
  late final Float64List _window;
  late final Float64List _re;
  late final Float64List _im;
  late final Float64List _logMag;
  late final Float64List _prefix;
  final List<double> _noteFrequencies = [];

  /// Number of most recent samples used for [ChordAnalysis.levelDb] (about 50 ms).
  int get levelSamples => (sampleRate * 0.05).round();

  /// Analyzes the last [fftSize] samples of [samples] (fewer are zero-padded).
  /// Below [gateDb] the notes are not searched.
  ChordAnalysis analyze(List<double> samples, {double gateDb = -200}) {
    final n = fftSize;
    final count = math.min(n, samples.length);
    final offset = samples.length - count;

    final levelCount = math.min(levelSamples, count);
    var sum = 0.0;
    for (var i = samples.length - levelCount; i < samples.length; i++) {
      sum += samples[i] * samples[i];
    }
    final levelDb = levelCount == 0
        ? -120.0
        : math.max(-120.0, 10 * math.log(sum / levelCount + 1e-24) / math.ln10);
    if (levelDb < gateDb) return ChordAnalysis.silent(levelDb);

    final pad = n - count;
    for (var i = 0; i < n; i++) {
      _re[i] = i < pad ? 0 : samples[offset + i - pad] * _window[i];
      _im[i] = 0;
    }
    _fft.transform(_re, _im);

    final peaks = _findPeaks();
    if (peaks.isEmpty) return ChordAnalysis.silent(levelDb);
    final notes = _estimateNotes(peaks);
    final chroma = Float64List(12);
    for (final note in notes) {
      chroma[note.midi % 12] += note.strength;
    }
    return ChordAnalysis(levelDb: levelDb, notes: notes, chroma: chroma);
  }

  List<_Peak> _findPeaks() {
    final n = fftSize;
    final half = n ~/ 2;
    var maxLog = -1e9;
    for (var k = 0; k <= half; k++) {
      final m = math.sqrt(_re[k] * _re[k] + _im[k] * _im[k]);
      final l = math.log(m + 1e-12);
      _logMag[k] = l;
      _prefix[k + 1] = _prefix[k] + l;
    }
    final binHz = sampleRate / n;
    final kMin = math.max(2, (config.minFrequency / binHz).ceil());
    final kMax = math.min(half - 2, (config.maxFrequency / binHz).floor());
    for (var k = kMin; k <= kMax; k++) {
      if (_logMag[k] > maxLog) maxLog = _logMag[k];
    }
    final prominence = config.peakProminenceDb * math.ln10 / 20;
    final floor = maxLog - config.peakRangeDb * math.ln10 / 20;

    final peaks = <_Peak>[];
    for (var k = kMin; k <= kMax; k++) {
      final b = _logMag[k];
      if (b < floor || b <= _logMag[k - 1] || b < _logMag[k + 1]) continue;
      // Local level: mean log magnitude over about ±15 % in frequency.
      final w = math.max(6, (k * 0.15).round());
      final lo = math.max(0, k - w);
      final hi = math.min(half, k + w);
      final local = (_prefix[hi + 1] - _prefix[lo]) / (hi + 1 - lo);
      if (b - local < prominence) continue;
      final a = _logMag[k - 1];
      final c = _logMag[k + 1];
      final denom = a - 2 * b + c;
      final p = denom.abs() < 1e-12 ? 0.0 : 0.5 * (a - c) / denom;
      final logAmp = b - 0.25 * (a - c) * p;
      peaks.add(_Peak((k + p) * binHz, math.exp(logAmp)));
    }
    if (peaks.length > config.maxPeaks) {
      peaks.sort((x, y) => y.amplitude.compareTo(x.amplitude));
      peaks.removeRange(config.maxPeaks, peaks.length);
    }
    peaks.sort((x, y) => x.frequency.compareTo(y.frequency));
    for (final p in peaks) {
      p.residual = p.amplitude;
    }
    return peaks;
  }

  /// Index of the peak with the largest residual within [tolCents] of [freq], or -1.
  int _matchPeak(List<_Peak> peaks, double freq, double tolCents) {
    final ratio = math.pow(2, tolCents / 1200).toDouble();
    final lo = freq / ratio, hi = freq * ratio;
    // Binary search for the first peak >= lo.
    var a = 0, b = peaks.length;
    while (a < b) {
      final mid = (a + b) >> 1;
      if (peaks[mid].frequency < lo) {
        a = mid + 1;
      } else {
        b = mid;
      }
    }
    var best = -1;
    var bestAmp = 0.0;
    for (var i = a; i < peaks.length && peaks[i].frequency <= hi; i++) {
      if (peaks[i].residual > bestAmp) {
        bestAmp = peaks[i].residual;
        best = i;
      }
    }
    return best;
  }

  List<NoteEstimate> _estimateNotes(List<_Peak> peaks) {
    final cfg = config;
    final chosen = <int, double>{};
    double? first;
    final partialIdx = List<int>.filled(cfg.maxPartials + 1, -1);
    final partialAmp = Float64List(cfg.maxPartials + 1);

    for (var iter = 0; iter < cfg.maxNotes; iter++) {
      var bestSal = 0.0;
      var bestNote = -1;
      for (var ni = 0; ni < _noteFrequencies.length; ni++) {
        final midi = cfg.lowestNote + ni;
        if (chosen.containsKey(midi)) continue;
        final sal = _salience(peaks, _noteFrequencies[ni], null, null);
        if (sal > bestSal) {
          bestSal = sal;
          bestNote = ni;
        }
      }
      if (bestNote < 0) break;
      if (first == null) {
        first = bestSal;
      } else if (bestSal < first * cfg.minRelativeSalience) {
        break;
      }
      final f0 = _noteFrequencies[bestNote];
      chosen[cfg.lowestNote + bestNote] = bestSal;

      // Remove this note's partials, assuming a smooth partial envelope so that a
      // partial shared with another note is only partly removed.
      _salience(peaks, f0, partialIdx, partialAmp);
      final maxH = _maxPartial(f0);
      for (var h = 1; h <= maxH; h++) {
        final i = partialIdx[h];
        if (i < 0) continue;
        final smooth = _expectedPartial(partialAmp, h, maxH);
        final remove = math.min(partialAmp[h], smooth);
        peaks[i].residual = math.max(0, peaks[i].residual - remove);
      }
    }
    if (first == null || first <= 0) return const [];
    final notes = [
      for (final e in chosen.entries) NoteEstimate(e.key, e.value / first),
    ]..sort((a, b) => b.strength.compareTo(a.strength));
    return notes;
  }

  /// Expected amplitude of partial [h] of a note from its neighbouring partials
  /// (median of h-2..h+2 without h): a partial much louder than its neighbours is
  /// shared with another note, and only the expected part is removed.
  double _expectedPartial(Float64List amp, int h, int maxH) {
    final v = <double>[
      for (var j = h - 2; j <= h + 2; j++)
        if (j >= 1 && j <= maxH && j != h) amp[j],
    ]..sort();
    if (v.isEmpty) return amp[h];
    final m = v.length ~/ 2;
    return v.length.isOdd ? v[m] : (v[m - 1] + v[m]) / 2;
  }

  int _maxPartial(double f0) =>
      math.min(config.maxPartials, (config.maxFrequency / f0).floor());

  /// Salience of a note at [f0] from the residual peaks. When [idx]/[amp] are given,
  /// stores the matched peak and amplitude of each partial.
  double _salience(
    List<_Peak> peaks,
    double f0,
    List<int>? idx,
    Float64List? amp,
  ) {
    final cfg = config;
    final maxH = _maxPartial(f0);
    var sal = 0.0;
    var hasFirst = false, hasSecond = false;
    for (var h = 1; h <= maxH; h++) {
      final fh = h * f0 * math.sqrt(1 + cfg.inharmonicity * h * h);
      final tol = math.min(70.0, 30.0 + 5.0 * h);
      final i = _matchPeak(peaks, fh, tol);
      if (idx != null) idx[h] = i;
      if (i < 0) {
        if (amp != null) amp[h] = 0;
        continue;
      }
      final a = peaks[i].residual;
      if (amp != null) amp[h] = a;
      if (a <= 0) continue;
      if (h == 1) hasFirst = true;
      if (h == 2) hasSecond = true;
      sal +=
          math.pow(a, cfg.amplitudeExponent) /
          math.pow(h, cfg.partialWeightExponent);
    }
    final ok = f0 >= cfg.fundamentalRequiredAbove
        ? hasFirst
        : (hasFirst || hasSecond);
    return ok ? sal : 0;
  }
}
