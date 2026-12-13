/// A running lesson: the chords to play, how attempts are judged, and the hints.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../audio/chord_detector.dart';
import '../music/chords.dart';
import '../music/notes.dart';
import '../music/progressions.dart';
import 'settings.dart';

/// One chord of the lesson.
class LessonItem {
  const LessonItem(this.chord, {this.numeral, this.key});

  final Chord chord;

  /// Progressions: roman numeral of the chord in its key ("vi").
  final String? numeral;

  /// Progressions: pitch class of the key.
  final int? key;
}

enum AttemptResult { correct, wrong }

/// A judged attempt, for the screen's animations.
class LessonFeedback {
  const LessonFeedback(this.result, this.item, this.serial);

  final AttemptResult result;
  final LessonItem item;

  /// Increases with each attempt.
  final int serial;
}

/// A hint dot on a key.
class HintMark {
  const HintMark(this.midi, this.label, {required this.primary});

  final int midi;
  final String label;

  /// In the base octave (drawn strongly); others are faded.
  final bool primary;
}

class LessonController extends ChangeNotifier {
  LessonController({
    required this.module,
    required this._settings,
    math.Random? random,
  }) : _random = random ?? math.Random() {
    _fill();
  }

  final LessonModule module;
  LessonSettings _settings;
  final math.Random _random;
  final List<LessonItem> _queue = [];

  int correct = 0;
  int wrong = 0;
  int streak = 0;

  /// A wrong attempt was made on the current chord (for "Only on wrong" hints).
  bool wrongOnCurrent = false;

  /// The latest judged attempt.
  LessonFeedback? feedback;
  int _serial = 0;

  /// Increases each time the lesson moves to the next chord.
  int advanceCount = 0;

  /// Notes chosen on the on-screen keyboard.
  final Set<int> selected = {};

  /// Result shown on the selected notes until they are cleared.
  AttemptResult? selectionResult;
  bool _selectionLocked = false;

  Set<int> _held = const {};
  bool _awaitRelease = false;
  Timer? _wrongTimer;
  Timer? _selectionTimer;

  LessonSettings get settings => _settings;
  LessonItem get current => _queue.first;

  /// The next chords after [current].
  List<LessonItem> get upcoming =>
      _queue.sublist(1, math.min(_queue.length, 7));

  ChordCheck get check => ChordCheck(
    strict: _settings.strict,
    checkBass: module == LessonModule.inversions,
  );

  set settings(LessonSettings s) {
    _settings = s;
    _queue.clear();
    wrongOnCurrent = false;
    selected.clear();
    _fill();
    notifyListeners();
  }

  // ---------------------------------------------------------------- Chords to play

  void _fill() {
    while (_queue.length < 10) {
      _queue.addAll(_generate());
    }
  }

  List<ChordQuality> get _qualities => [
    for (final g in QualityGroup.values)
      if (_settings.qualities.contains(g)) ...g.qualities,
  ];

  T _pick<T>(List<T> list) => list[_random.nextInt(list.length)];

  List<LessonItem> _generate() {
    final roots = _settings.roots.isEmpty ? [0] : _settings.roots.toList();
    switch (module) {
      case LessonModule.chords:
      case LessonModule.inversions:
        final qualities = _qualities.isEmpty
            ? [ChordQuality.major]
            : _qualities;
        for (var attempt = 0; attempt < 8; attempt++) {
          final q = _pick(qualities);
          var inversion = 0;
          if (module == LessonModule.inversions) {
            final allowed = _settings.inversions
                .where((i) => i < q.size)
                .toList();
            inversion = allowed.isEmpty ? 0 : _pick(allowed);
          }
          final chord = Chord(_pick(roots), q, inversion);
          final last = _queue.isEmpty ? null : _queue.last.chord;
          if (chord != last || attempt == 7) return [LessonItem(chord)];
        }
        return [LessonItem(Chord(_pick(roots), qualities.first))];
      case LessonModule.progressions:
        final progressions = _settings.progressions.isEmpty
            ? Progression.values
            : _settings.progressions.toList();
        final p = _pick(progressions);
        final key = _pick(roots);
        return [
          for (final d in p.degrees)
            LessonItem(
              d.chordIn(key, sevenths: _settings.sevenths),
              numeral: d.label(sevenths: _settings.sevenths),
              key: key,
            ),
        ];
    }
  }

  // ---------------------------------------------------------------- Attempts

  /// Keys held on a MIDI keyboard changed.
  void midiNotesChanged(Set<int> held) {
    _held = {...held};
    if (_held.isEmpty) {
      _awaitRelease = false;
      _wrongTimer?.cancel();
      return;
    }
    if (_awaitRelease) return;
    final target = current.chord;
    if (check.matches(target, _held)) {
      _wrongTimer?.cancel();
      _awaitRelease = true;
      _judge(AttemptResult.correct);
      return;
    }
    if (_held.length >= target.size) {
      // Give the other fingers a moment before calling it wrong.
      _wrongTimer?.cancel();
      _wrongTimer = Timer(const Duration(milliseconds: 350), () {
        if (!_awaitRelease &&
            _held.length >= target.size &&
            !check.matches(target, _held)) {
          _awaitRelease = true;
          _judge(AttemptResult.wrong);
        }
      });
    }
  }

  /// A key of the on-screen keyboard was tapped: notes stay selected until the chord
  /// is complete.
  void tapKey(int midi) {
    if (_selectionLocked) return;
    if (!selected.remove(midi)) selected.add(midi);
    final target = current.chord;
    if (check.matches(target, selected)) {
      _lockSelection(AttemptResult.correct, const Duration(milliseconds: 450));
      _judge(AttemptResult.correct);
    } else if (selected.length >= target.size) {
      _lockSelection(AttemptResult.wrong, const Duration(milliseconds: 750));
      _judge(AttemptResult.wrong);
    } else {
      notifyListeners();
    }
  }

  void _lockSelection(AttemptResult result, Duration d) {
    _selectionLocked = true;
    selectionResult = result;
    _selectionTimer?.cancel();
    _selectionTimer = Timer(d, () {
      _selectionLocked = false;
      selectionResult = null;
      selected.clear();
      notifyListeners();
    });
  }

  /// A chord attempt heard through the microphone.
  void micDetection(ChordDetection d) =>
      _judge(d.matchesTarget ? AttemptResult.correct : AttemptResult.wrong);

  void _judge(AttemptResult result) {
    final item = current;
    feedback = LessonFeedback(result, item, ++_serial);
    if (result == AttemptResult.correct) {
      correct++;
      streak++;
      _advance();
    } else {
      wrong++;
      streak = 0;
      wrongOnCurrent = true;
      if (_settings.moveOnWrong) _advance();
    }
    notifyListeners();
  }

  /// Skips the current chord.
  void skip() {
    _advance();
    notifyListeners();
  }

  void _advance() {
    _queue.removeAt(0);
    _fill();
    wrongOnCurrent = false;
    advanceCount++;
  }

  // ---------------------------------------------------------------- Hints

  /// Close voicing of the current chord from the base octave (the C at [middleC]),
  /// moved by octaves to fit in [low]..[high].
  static List<int>? baseVoicing(Chord chord, int low, int high, int middleC) {
    var v = chord.voicingFrom(middleC);
    while (v.last > high && v.first - 12 >= low) {
      v = [for (final n in v) n - 12];
    }
    while (v.first < low && v.last + 12 <= high) {
      v = [for (final n in v) n + 12];
    }
    if (v.first < low || v.last > high) return null;
    return v;
  }

  /// How the current chord's notes are named: progressions follow their key.
  Accidentals accidentalsFor(LessonItem item) => item.key == null
      ? _settings.accidentals
      : spellingForKey(item.key!, _settings.accidentals);

  bool get hintsVisible => switch (_settings.hints) {
    HintMode.none => false,
    HintMode.all || HintMode.rootOnly => true,
    HintMode.onWrong => wrongOnCurrent,
  };

  List<HintMark> hints({
    required int low,
    required int high,
    required int middleC,
  }) {
    if (!hintsVisible) return const [];
    final chord = current.chord;
    final base = baseVoicing(chord, low, high, middleC);
    if (base == null) return const [];
    final voicings = <List<int>>[base];
    if (!_settings.hintsBaseOctaveOnly) {
      for (var shift = -48; shift <= 48; shift += 12) {
        if (shift == 0) continue;
        final v = [for (final n in base) n + shift];
        if (v.first >= low && v.last <= high) voicings.add(v);
      }
    }
    return [
      for (final v in voicings)
        for (final n in v)
          if (_settings.hints != HintMode.rootOnly || n % 12 == chord.root)
            HintMark(
              n,
              pitchClassName(n % 12, accidentalsFor(current)),
              primary: identical(v, base),
            ),
    ];
  }

  @override
  void dispose() {
    _wrongTimer?.cancel();
    _selectionTimer?.cancel();
    super.dispose();
  }
}
