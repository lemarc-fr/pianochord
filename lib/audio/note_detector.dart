/// Turns the analysis of successive audio windows into single notes played one after
/// another (Scales lesson).
///
/// A note counts once, just after an attack: the sound starts from silence, gets
/// clearly louder (a note struck again), or another note name becomes the strongest
/// (legato playing). It must then stay the strongest note for a few windows (about
/// 0.1 s). A note heard in another octave (a harmonic) does not count again.
library;

import 'dart:collection';
import 'dart:math' as math;

import 'chord_analyzer.dart';

class NoteDetector {
  NoteDetector({this.gateDb = -45});

  /// Sounds quieter than this (dBFS) are ignored.
  double gateDb;

  /// Windows a note must be the strongest before it counts.
  static const stableFrames = 2;

  /// Windows after an attack in which a note may count.
  static const attackFrames = 6;

  /// A rise of this much (dB) within a few windows is a new attack.
  static const onsetRiseDb = 5.0;

  int _frame = 0;
  int _lastAttack = -100;
  int _armed = 0;
  bool _silent = true;
  int? _lastTop;
  int? _candidate;
  int _streak = 0;
  final Queue<double> _recentLevels = Queue();

  /// Forgets the current sound: the next note counts.
  void reset() {
    _armed = 0;
    _silent = true;
    _lastTop = null;
    _candidate = null;
    _streak = 0;
    _recentLevels.clear();
  }

  /// Processes one window. Returns the MIDI number of a note when one is played.
  int? process(ChordAnalysis a) {
    _frame++;
    final level = a.levelDb;
    final recentMin = _recentLevels.isEmpty
        ? level
        : _recentLevels.reduce(math.min);
    _recentLevels.addLast(level);
    if (_recentLevels.length > 4) _recentLevels.removeFirst();

    if (level < gateDb - 3) {
      _silent = true;
      _armed = 0;
      _lastTop = null;
      return null;
    }
    if (level < gateDb) return null;

    final top = a.notes.isEmpty ? null : a.notes.first;
    final rise = level - recentMin >= onsetRiseDb && _frame - _lastAttack > 4;
    final newNote = top != null && top.midi % 12 != _lastTop;
    if (_silent || rise || newNote) {
      if (_armed == 0) {
        _candidate = null;
        _streak = 0;
      }
      _armed = attackFrames;
      _lastAttack = _frame;
    }
    _silent = false;
    if (top != null) _lastTop = top.midi % 12;

    if (_armed == 0 || top == null) return null;
    _armed--;
    _streak = top.midi == _candidate ? _streak + 1 : 1;
    _candidate = top.midi;
    if (_streak < stableFrames) return null;
    _armed = 0;
    _candidate = null;
    _streak = 0;
    return top.midi;
  }
}
