/// A running lesson: the chords to play, how attempts are judged, and the hints.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../audio/chord_detector.dart';
import '../music/chords.dart';
import '../music/notes.dart';
import '../music/progressions.dart';
import '../music/scales.dart';
import '../music/slash_chords.dart';
import 'settings.dart';

/// One chord (or scale) of the lesson.
class LessonItem {
  const LessonItem(this.chord, {this.numeral, this.key}) : scale = null;

  /// A scale to play; [chord] is then its tonic triad.
  LessonItem.scale(Scale this.scale)
    : chord = scale.tonicChord,
      numeral = null,
      key = scale.key;

  final Chord chord;

  /// Progressions: roman numeral of the chord in its key ("vi").
  final String? numeral;

  /// Progressions: pitch class of the key. Scales: of the major key whose signature
  /// names its notes.
  final int? key;

  /// Scales: the scale to play, note by note.
  final Scale? scale;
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
  const HintMark(
    this.midi,
    this.label, {
    required this.primary,
    this.root = false,
  });

  final int midi;
  final String label;

  /// In the base octave (drawn strongly); others are faded.
  final bool primary;

  /// The chord's root (its letter is drawn dark).
  final bool root;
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

  /// Scales: how many notes of the current scale have been played.
  int scaleStep = 0;

  /// Scales: a note played out of order, shown in red for a moment.
  int? wrongNote;

  /// Scales: MIDI note of the lower tonic, from the first note played on a keyboard.
  int? _scaleTonic;

  Set<int> _held = const {};
  bool _awaitRelease = false;
  Timer? _wrongTimer;
  Timer? _selectionTimer;
  Timer? _wrongNoteTimer;

  LessonSettings get settings => _settings;
  LessonItem get current => _queue.first;

  /// The next chords after [current].
  List<LessonItem> get upcoming =>
      _queue.sublist(1, math.min(_queue.length, 7));

  bool get _isScales => module == LessonModule.scales;

  ChordCheck get check => ChordCheck(
    strict: _settings.strict,
    checkBass:
        module == LessonModule.inversions || module == LessonModule.slashChords,
  );

  set settings(LessonSettings s) {
    _settings = s;
    _queue.clear();
    wrongOnCurrent = false;
    selected.clear();
    selectionResult = null;
    _resetScale();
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
      case LessonModule.slashChords:
        final qualities = _qualities.isEmpty
            ? [ChordQuality.major]
            : _qualities;
        final basses = _settings.slashBasses.isEmpty
            ? [SlashBass.fourth]
            : _settings.slashBasses.toList();
        Chord? chord;
        for (var attempt = 0; attempt < 8; attempt++) {
          chord = _pick(basses).chord(_pick(roots), _pick(qualities));
          final last = _queue.isEmpty ? null : _queue.last.chord;
          if (chord != last) break;
        }
        return [LessonItem(chord!)];
      case LessonModule.scales:
        final types = _settings.scales.isEmpty
            ? [ScaleType.major]
            : _settings.scales.toList();
        final directions = _settings.scaleDirections.isEmpty
            ? [ScaleDirection.up]
            : _settings.scaleDirections.toList();
        Scale? scale;
        for (var attempt = 0; attempt < 8; attempt++) {
          scale = Scale(_pick(roots), _pick(types), _pick(directions));
          final last = _queue.isEmpty ? null : _queue.last.scale;
          if (scale != last) break;
        }
        return [LessonItem.scale(scale!)];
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
    if (_isScales) {
      // Each key pressed is the next note; holding keys (legato) is fine.
      final pressed = held.difference(_held).toList()..sort();
      _held = {...held};
      for (final n in pressed) {
        _scaleNote(n, octaveKnown: true);
      }
      return;
    }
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
    if (_held.length >= target.noteCount) {
      // Give the other fingers a moment before calling it wrong.
      _wrongTimer?.cancel();
      _wrongTimer = Timer(const Duration(milliseconds: 350), () {
        if (!_awaitRelease &&
            _held.length >= target.noteCount &&
            !check.matches(target, _held)) {
          _awaitRelease = true;
          _judge(AttemptResult.wrong);
        }
      });
    }
  }

  /// A key of the on-screen keyboard was tapped: notes stay selected until the chord
  /// is complete. A note outside the chord is wrong at once.
  /// Scales: each tap is the next note.
  void tapKey(int midi) {
    if (_isScales) {
      _scaleNote(midi, octaveKnown: true);
      return;
    }
    if (_selectionLocked) return;
    final added = selected.add(midi);
    if (!added) selected.remove(midi);
    final target = current.chord;
    if (check.matches(target, selected)) {
      _lockSelection(AttemptResult.correct, const Duration(milliseconds: 450));
      _judge(AttemptResult.correct);
    } else if ((added && !target.pitchClasses.contains(midi % 12)) ||
        selected.length >= target.noteCount) {
      // Start over: the staff shows the mistake (current chord in red).
      selected.clear();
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

  /// Scales: a single note heard through the microphone. Its octave is not trusted
  /// (only the note name is checked, even in strict mode).
  void micNote(int midi) {
    if (_isScales) _scaleNote(midi, octaveKnown: false);
  }

  /// Scales: the next note of the scale was played. A wrong note counts as a mistake
  /// and the same note is asked again; the scale counts as correct once complete.
  /// Strict mode: each note must also be in the octave the scale started in.
  void _scaleNote(int midi, {required bool octaveKnown}) {
    final scale = current.scale;
    if (scale == null) return;
    if (selectionResult != null) {
      // The previous scale is still shown in green: start the next one.
      _selectionTimer?.cancel();
      selectionResult = null;
      selected.clear();
    }
    final offset = scale.offsets[scaleStep];
    var ok = midi % 12 == scale.pitchClassAt(scaleStep);
    if (ok && octaveKnown) {
      if (scaleStep == 0) {
        _scaleTonic = midi - offset;
      } else if (_settings.strict && _scaleTonic != null) {
        ok = midi == _scaleTonic! + offset;
      }
    }
    if (!ok) {
      wrongNote = midi;
      _wrongNoteTimer?.cancel();
      _wrongNoteTimer = Timer(const Duration(milliseconds: 450), () {
        wrongNote = null;
        notifyListeners();
      });
      _judge(AttemptResult.wrong);
      return;
    }
    wrongNote = null;
    selected.add(midi);
    scaleStep++;
    if (scaleStep < scale.length) {
      notifyListeners();
      return;
    }
    // Complete: the notes stay green until the next note or for a moment.
    selectionResult = AttemptResult.correct;
    _selectionTimer?.cancel();
    _selectionTimer = Timer(const Duration(milliseconds: 900), () {
      selectionResult = null;
      selected.clear();
      notifyListeners();
    });
    _judge(AttemptResult.correct);
  }

  void _resetScale() {
    scaleStep = 0;
    _scaleTonic = null;
    if (_isScales && selectionResult == null) selected.clear();
  }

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
    _resetScale();
    advanceCount++;
  }

  // ---------------------------------------------------------------- Hints

  /// Close voicing of the current chord from the base octave (the C at [middleC]),
  /// moved by octaves to fit in [low]..[high].
  static List<int>? baseVoicing(Chord chord, int low, int high, int middleC) =>
      _fit(chord.voicingFrom(middleC), low, high);

  /// [notes] moved by octaves to fit in [low]..[high], or null if they cannot.
  static List<int>? _fit(List<int> notes, int low, int high) {
    var v = notes;
    int lowest() => v.reduce(math.min);
    int highest() => v.reduce(math.max);
    while (highest() > high && lowest() - 12 >= low) {
      v = [for (final n in v) n - 12];
    }
    while (lowest() < low && highest() + 12 <= high) {
      v = [for (final n in v) n + 12];
    }
    if (lowest() < low || highest() > high) return null;
    return v;
  }

  /// Scales: the notes of [scale] in playing order, from the tonic at or above the
  /// base octave's C ([middleC]), moved by octaves to fit in [low]..[high].
  static List<int>? baseScale(Scale scale, int low, int high, int middleC) =>
      _fit(scale.notesFrom(middleC + scale.root), low, high);

  /// Scales: the current scale's notes in playing order, in the octave the player
  /// started it in (else as [baseScale]).
  List<int>? scaleNotes({
    required int low,
    required int high,
    required int middleC,
  }) {
    final scale = current.scale;
    if (scale == null) return null;
    final tonic = _scaleTonic;
    if (tonic != null) {
      final notes = scale.notesFrom(tonic);
      if (notes.every((n) => n >= low && n <= high)) return notes;
    }
    return baseScale(scale, low, high, middleC);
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
    if (_isScales) return _scaleHints(low: low, high: high, middleC: middleC);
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
              root: n % 12 == chord.root,
            ),
    ];
  }

  /// Scales: the notes still to play, the next one drawn strongly. Root only: the
  /// tonics still to play.
  List<HintMark> _scaleHints({
    required int low,
    required int high,
    required int middleC,
  }) {
    final scale = current.scale!;
    final notes = scaleNotes(low: low, high: high, middleC: middleC);
    if (notes == null) return const [];
    final accidentals = accidentalsFor(current);
    final seen = <int>{};
    return [
      for (var i = scaleStep; i < notes.length; i++)
        if ((_settings.hints != HintMode.rootOnly ||
                notes[i] % 12 == scale.root) &&
            seen.add(notes[i]))
          HintMark(
            notes[i],
            pitchClassName(notes[i] % 12, accidentals),
            primary: i == scaleStep,
            root: notes[i] % 12 == scale.root,
          ),
    ];
  }

  @override
  void dispose() {
    _wrongTimer?.cancel();
    _selectionTimer?.cancel();
    _wrongNoteTimer?.cancel();
    super.dispose();
  }
}
