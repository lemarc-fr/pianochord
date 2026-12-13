/// Turns the analysis of successive audio windows into chord attempts.
///
/// A chord counts once: it must be heard steadily for a few windows (about 0.15 s)
/// after the sound starts, and nothing more is reported until the sound stops (or
/// fades well below its peak) or a new attack is heard.
library;

import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';

import '../music/chords.dart';
import 'chord_analyzer.dart';

/// One chord attempt heard through the microphone.
class ChordDetection {
  const ChordDetection({
    required this.chord,
    required this.score,
    required this.matchesTarget,
  });

  /// The chord heard (the target itself when it matched).
  final Chord chord;

  /// 0–100.
  final double score;

  /// True when a target was set and the notes heard are the target's.
  final bool matchesTarget;

  @override
  String toString() =>
      'ChordDetection($chord, ${score.round()}, $matchesTarget)';
}

enum DetectorState { idle, listening, heard }

class ChordDetector {
  ChordDetector({this.minScore = 65, this.gateDb = -45});

  /// Minimum score (0–100) for a chord to count.
  double minScore;

  /// Sounds quieter than this (dBFS) are ignored.
  double gateDb;

  /// The chord the lesson asks for. When set, it is accepted as soon as it scores at
  /// least [minScore] and about as well as the best chord (same notes named
  /// differently, e.g. C aug / E aug, score the same).
  Chord? target;

  /// Windows to skip after an attack (hammer noise).
  static const settleFrames = 2;

  /// Windows the same chord must be heard before it counts.
  static const stableFrames = 3;

  /// Windows the target must be heard before it counts.
  static const targetFrames = 2;

  /// A rise of this much (dB) within a few windows is a new attack.
  static const onsetRiseDb = 6.0;

  /// Once this far (dB) below its peak, the sound is considered released.
  static const releaseDropDb = 20.0;

  DetectorState _state = DetectorState.idle;
  bool _armed = true;
  int _frames = 0;
  int _stable = 0;
  int _targetStreak = 0;
  Set<int>? _lastBest;
  double _peakDb = -120;
  final Float64List _chroma = Float64List(12);
  final Queue<double> _recentLevels = Queue();

  /// Best chords for the sound being heard (empty in silence).
  List<ChordCandidate> candidates = const [];

  DetectorState get state => _state;

  /// Forgets the current sound: the next attack starts a new attempt.
  void reset() {
    _state = DetectorState.idle;
    _armed = true;
    _recentLevels.clear();
    candidates = const [];
  }

  /// Ignores the current sound until it stops (e.g. the app's own sound played).
  void ignoreCurrentSound() {
    _state = DetectorState.idle;
    _armed = false;
    candidates = const [];
  }

  /// Processes one window. Returns a chord attempt when one is complete.
  ChordDetection? process(ChordAnalysis a) {
    final level = a.levelDb;
    final recentMin = _recentLevels.isEmpty
        ? level
        : _recentLevels.reduce(math.min);
    _recentLevels.addLast(level);
    if (_recentLevels.length > 4) _recentLevels.removeFirst();
    final rising = level - recentMin >= onsetRiseDb;

    if (level < gateDb - 3) {
      _state = DetectorState.idle;
      _armed = true;
      candidates = const [];
      return null;
    }

    switch (_state) {
      case DetectorState.idle:
        if (level >= gateDb && (_armed || rising)) _start(level);
        return null;
      case DetectorState.listening:
      case DetectorState.heard:
        _peakDb = math.max(_peakDb, level);
        if (level < _peakDb - releaseDropDb) {
          _state = DetectorState.idle;
          _armed = false;
          candidates = const [];
          return null;
        }
        if (rising && _frames > settleFrames) {
          _start(level);
          return null;
        }
    }

    _frames++;
    if (_frames <= settleFrames) return null;
    for (var pc = 0; pc < 12; pc++) {
      _chroma[pc] = _chroma[pc] * 0.65 + a.chroma[pc];
    }
    final ranked = rankChords(_chroma, bassPitchClass: a.bassPitchClass);
    candidates = ranked;
    if (_state == DetectorState.heard || ranked.isEmpty) return null;

    final best = ranked.first;
    final target = this.target;
    if (target != null) {
      final ts = chordScore(_chroma, target.pitchClasses);
      if (ts >= minScore && ts >= best.score - 3) {
        _targetStreak++;
      } else {
        _targetStreak = 0;
      }
      if (_targetStreak >= targetFrames) {
        _state = DetectorState.heard;
        return ChordDetection(chord: target, score: ts, matchesTarget: true);
      }
    }

    if (best.score >= minScore) {
      final pcs = best.chord.pitchClasses;
      final same =
          _lastBest != null &&
          _lastBest!.length == pcs.length &&
          _lastBest!.containsAll(pcs);
      _stable = same ? _stable + 1 : 1;
      _lastBest = pcs;
      if (_stable >= stableFrames) {
        _state = DetectorState.heard;
        return ChordDetection(
          chord: best.chord,
          score: best.score,
          matchesTarget: target != null && best.chord.samePitchClasses(target),
        );
      }
    } else {
      _stable = 0;
      _lastBest = null;
    }
    return null;
  }

  void _start(double level) {
    _state = DetectorState.listening;
    _armed = false;
    _frames = 0;
    _stable = 0;
    _targetStreak = 0;
    _lastBest = null;
    _peakDb = level;
    _chroma.fillRange(0, 12, 0);
  }
}
