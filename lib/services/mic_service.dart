/// Microphone chord recognition for the whole app: starts the microphone while a screen
/// needs it, turns audio into chord attempts, and pauses while a MIDI keyboard is
/// connected or the app is in the background.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../audio/chord_analyzer.dart';
import '../audio/chord_detector.dart';
import '../audio/note_detector.dart';
import '../audio/recognition_pipeline.dart';
import '../music/chords.dart';
import '../platform/mic_source.dart';
import '../state/settings.dart';

enum MicStatus { off, starting, listening, pausedForMidi, denied, unavailable }

class RecognizedChord {
  const RecognizedChord(this.chord, this.score, this.time);

  final Chord chord;
  final double score;
  final DateTime time;
}

enum CalibrationPhase { quiet, play, done }

class CalibrationResult {
  const CalibrationResult({required this.noiseDb, this.gateDb});

  final double noiseDb;

  /// Null when no chord was heard (sensitivity unchanged).
  final double? gateDb;
}

class MicService extends ChangeNotifier with WidgetsBindingObserver {
  MicService({required this.settings, MicSource? source})
    : _source = source ?? MicSource() {
    WidgetsBinding.instance.addObserver(this);
    settings.addListener(_onSettings);
  }

  final AppSettings settings;
  final MicSource _source;

  void _onSettings() => scheduleMicrotask(_update);
  final ChordDetector detector = ChordDetector();

  /// Single notes played one after another (Scales lesson).
  final NoteDetector noteDetector = NoteDetector();
  RecognitionPipeline? _pipeline;
  StreamSubscription<Float32List>? _sub;

  int _users = 0;
  bool _midiConnected = false;
  bool _background = false;
  bool _running = false;
  bool _busy = false;
  DateTime _suppressUntil = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastNotify = DateTime.fromMillisecondsSinceEpoch(0);
  void Function(double levelDb)? _calibrationTap;

  MicStatus status = MicStatus.off;

  /// Loudness of the latest audio (dBFS).
  double levelDb = -120;

  /// Notes heard in the latest audio window.
  List<NoteEstimate> notes = const [];

  /// Best chords for the sound being heard.
  List<ChordCandidate> candidates = const [];

  /// Latest chord attempts, newest first.
  final List<RecognizedChord> recognized = [];

  final _detections = StreamController<ChordDetection>.broadcast();
  final _notes = StreamController<int>.broadcast();

  /// Every chord attempt heard.
  Stream<ChordDetection> get detections => _detections.stream;

  /// Every single note heard (MIDI number; its octave may be wrong).
  Stream<int> get noteDetections => _notes.stream;

  bool get isListening => status == MicStatus.listening;

  /// A screen that needs the microphone calls [acquire] when shown and [release]
  /// when closed.
  /// The change is applied after the current frame work (screens call these from
  /// initState / dispose, when listeners must not be notified).
  void acquire() {
    _users++;
    scheduleMicrotask(_update);
  }

  void release() {
    _users = math.max(0, _users - 1);
    scheduleMicrotask(_update);
  }

  set midiConnected(bool v) {
    if (v == _midiConnected) return;
    _midiConnected = v;
    scheduleMicrotask(_update);
  }

  /// The chord the lesson asks for (see [ChordDetector.target]).
  set target(Chord? chord) => detector.target = chord;

  /// Ignore the microphone while the app plays its own sound.
  void suppressFor(Duration d) {
    final until = DateTime.now().add(d + const Duration(milliseconds: 250));
    if (until.isAfter(_suppressUntil)) _suppressUntil = until;
    detector.ignoreCurrentSound();
  }

  void clearRecognized() {
    recognized.clear();
    notifyListeners();
  }

  /// Retry after a refusal (the user may have allowed the microphone meanwhile).
  void retry() {
    if (status == MicStatus.denied || status == MicStatus.unavailable) {
      status = MicStatus.off;
      scheduleMicrotask(_update);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _background = state != AppLifecycleState.resumed;
    _update();
  }

  bool get _wanted =>
      _users > 0 && settings.micEnabled && !_midiConnected && !_background;

  Future<void> _update() async {
    if (_busy || _disposed) return;
    final wanted = _wanted;
    if (wanted && !_running) {
      if (status == MicStatus.denied || status == MicStatus.unavailable) return;
      _busy = true;
      await _start();
      _busy = false;
      if (!_wanted) await _update();
    } else if (!wanted && _running) {
      _busy = true;
      await _stop();
      _busy = false;
      if (_wanted) await _update();
    } else {
      final s = _running
          ? MicStatus.listening
          : _midiConnected && _users > 0
          ? MicStatus.pausedForMidi
          : (status == MicStatus.denied || status == MicStatus.unavailable)
          ? status
          : MicStatus.off;
      if (s != status) {
        status = s;
        notifyListeners();
      }
    }
  }

  Future<void> _start() async {
    status = MicStatus.starting;
    notifyListeners();
    try {
      final rate = await _source.start();
      _pipeline = RecognitionPipeline(sampleRate: rate, detector: detector);
      _sub = _source.samples.listen(_onSamples);
      _running = true;
      status = MicStatus.listening;
    } on MicPermissionDenied {
      status = MicStatus.denied;
    } catch (_) {
      status = MicStatus.unavailable;
    }
    notifyListeners();
  }

  Future<void> _stop() async {
    await _sub?.cancel();
    _sub = null;
    try {
      await _source.stop();
    } catch (_) {
      // Already stopped.
    }
    _running = false;
    _pipeline = null;
    detector.reset();
    noteDetector.reset();
    levelDb = -120;
    notes = const [];
    candidates = const [];
    status = _midiConnected && _users > 0
        ? MicStatus.pausedForMidi
        : MicStatus.off;
    notifyListeners();
  }

  void _onSamples(Float32List chunk) {
    final pipeline = _pipeline;
    if (pipeline == null) return;
    detector
      ..minScore = settings.minScore
      ..gateDb = settings.gateDb;
    noteDetector.gateDb = settings.gateDb;
    final suppressed = DateTime.now().isBefore(_suppressUntil);
    if (suppressed) detector.ignoreCurrentSound();
    final heardNotes = <int>[];
    final found = pipeline.addSamples(
      chunk,
      onFrame: (a) {
        levelDb = a.levelDb;
        notes = a.notes;
        final n = noteDetector.process(a);
        if (n != null) heardNotes.add(n);
        _calibrationTap?.call(a.levelDb);
      },
    );
    candidates = detector.candidates;
    if (!suppressed) {
      for (final d in found) {
        recognized.insert(0, RecognizedChord(d.chord, d.score, DateTime.now()));
        if (recognized.length > 30) recognized.removeLast();
        _detections.add(d);
      }
      heardNotes.forEach(_notes.add);
    }
    final now = DateTime.now();
    if (found.isNotEmpty ||
        heardNotes.isNotEmpty ||
        now.difference(_lastNotify) > const Duration(milliseconds: 60)) {
      _lastNotify = now;
      notifyListeners();
    }
  }

  /// Measures the room noise (2 s of silence), then the level of a chord, and sets the
  /// noise floor and the sensitivity from them.
  Future<CalibrationResult?> calibrate(
    void Function(CalibrationPhase phase) onPhase,
  ) async {
    acquire();
    try {
      // Wait for the microphone.
      for (var i = 0; i < 50 && !_running; i++) {
        if (status == MicStatus.denied || status == MicStatus.unavailable) {
          return null;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      if (!_running) return null;

      onPhase(CalibrationPhase.quiet);
      final quiet = <double>[];
      _calibrationTap = quiet.add;
      await Future<void>.delayed(const Duration(seconds: 2));
      if (quiet.isEmpty) return null;
      quiet.sort();
      final noise = quiet[quiet.length ~/ 2];

      onPhase(CalibrationPhase.play);
      var peak = -200.0;
      DateTime? heardAt;
      final done = Completer<void>();
      _calibrationTap = (level) {
        if (heardAt == null && level > noise + 12) heardAt = DateTime.now();
        if (heardAt != null) {
          peak = math.max(peak, level);
          if (DateTime.now().difference(heardAt!) >
                  const Duration(milliseconds: 1500) &&
              !done.isCompleted) {
            done.complete();
          }
        }
      };
      await Future.any([
        done.future,
        Future<void>.delayed(const Duration(seconds: 7)),
      ]);
      _calibrationTap = null;

      settings.noiseFloorDb = noise;
      double? gate;
      if (heardAt != null && peak > noise + 12) {
        gate = math.max(noise + 6, noise + 0.35 * (peak - noise));
        settings.sensitivity = ((1 - (gate - noise - 6) / 30) * 100)
            .clamp(0, 100)
            .roundToDouble();
        gate = settings.gateDb;
      }
      onPhase(CalibrationPhase.done);
      return CalibrationResult(noiseDb: noise, gateDb: gate);
    } finally {
      _calibrationTap = null;
      release();
    }
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    settings.removeListener(_onSettings);
    _stop();
    _detections.close();
    _notes.close();
    super.dispose();
  }
}
