import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../audio/chord_detector.dart';
import '../l10n/l10n.dart';
import '../music/notes.dart';
import '../music/scales.dart';
import '../platform/midi_source.dart';
import '../services/mic_service.dart';
import '../services/midi_service.dart';
import '../services/screen_awake.dart';
import '../services/sound_service.dart';
import '../state/lesson_controller.dart';
import '../state/settings.dart';
import '../theme/app_theme.dart';
import '../widgets/chord_staff.dart';
import '../widgets/piano_keyboard.dart';
import 'lesson_settings_screen.dart';
import 'mic_settings_screen.dart';
import 'piano_config_screen.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.module});

  final LessonModule module;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final AppSettings _settings = context.read<AppSettings>();
  late final MicService _mic = context.read<MicService>();
  late final MidiService _midi = context.read<MidiService>();
  late final SoundService _sound = context.read<SoundService>();
  late final LessonController _lesson = LessonController(
    module: widget.module,
    settings: _settings.lesson(widget.module),
  );
  StreamSubscription<ChordDetection>? _micSub;
  StreamSubscription<int>? _micNoteSub;
  StreamSubscription<MidiNote>? _midiSub;

  bool get _usesMic => widget.module.supportsMicrophone;
  bool get _isScales => widget.module == LessonModule.scales;

  /// Attempts only count while the lesson is the visible screen.
  bool get _isVisible =>
      mounted && (ModalRoute.of(context)?.isCurrent ?? false);

  @override
  void initState() {
    super.initState();
    _settings.addListener(_onSettings);
    _lesson.addListener(_onLesson);
    _mic.target = _lesson.current.chord;
    if (_usesMic) {
      _mic.acquire();
      if (_isScales) {
        _micNoteSub = _mic.noteDetections.listen((n) {
          if (_isVisible) _lesson.micNote(n);
        });
      } else {
        _micSub = _mic.detections.listen((d) {
          if (_isVisible) _lesson.micDetection(d);
        });
      }
    }
    _midiSub = _midi.notes.listen((n) {
      if (!_isVisible) return;
      if (n.on) _sound.playNotes([n.note], seconds: 1.0);
      _lesson.midiNotesChanged(_midi.held);
    });
    keepScreenOn(true);
    // Full screen during the lesson, as long as one of its screens is open.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  void _onSettings() {
    final s = _settings.lesson(widget.module);
    if (!identical(s, _lesson.settings)) _lesson.settings = s;
  }

  void _onLesson() => _mic.target = _lesson.current.chord;

  @override
  void dispose() {
    _settings.removeListener(_onSettings);
    _micSub?.cancel();
    _micNoteSub?.cancel();
    _midiSub?.cancel();
    if (_usesMic) _mic.release();
    _mic.target = null;
    _lesson.dispose();
    keepScreenOn(false);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _playCurrent() {
    final scale = _lesson.current.scale;
    if (scale != null) {
      final notes = LessonController.baseScale(
        scale,
        _settings.rangeLow,
        _settings.rangeHigh,
        _settings.middleC,
      );
      for (final (i, n) in (notes ?? const <int>[]).indexed) {
        Future.delayed(Duration(milliseconds: 320 * i), () {
          if (mounted) _sound.playNotes([n], seconds: 0.6);
        });
      }
      return;
    }
    final v = LessonController.baseVoicing(
      _lesson.current.chord,
      _settings.rangeLow,
      _settings.rangeHigh,
      _settings.middleC,
    );
    if (v != null) _sound.playNotes(v);
  }

  void _push(Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final settings = context.watch<AppSettings>();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          iconSize: 36,
          icon: const Icon(Icons.arrow_back_ios),
          color: c.muted,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          _isScales ? l10n.playTheScale : l10n.playTheChord,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (_usesMic) const _MicButton(),
          IconButton(
            iconSize: 36,
            tooltip: settings.soundOn ? l10n.soundOn : l10n.soundOff,
            icon: Icon(
              settings.soundOn
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
            ),
            color: c.muted,
            onPressed: () => settings.soundOn = !settings.soundOn,
          ),
          IconButton(
            iconSize: 36,
            tooltip: l10n.pianoConfiguration,
            icon: const Icon(Icons.piano),
            color: c.muted,
            onPressed: () => _push(const PianoConfigScreen()),
          ),
          IconButton(
            iconSize: 36,
            tooltip: l10n.lessonSettings,
            icon: const Icon(Icons.settings_outlined),
            color: c.muted,
            onPressed: () => _push(LessonSettingsScreen(module: widget.module)),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _lesson,
          builder: (context, _) => Column(
            children: [
              const Spacer(flex: 20),
              _staff(context),
              const Spacer(flex: 59),
              _keyboard(context, settings),
              Expanded(
                flex: 64,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: _InputStatus(module: widget.module),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _staff(BuildContext context) {
    final l10n = context.l10n;
    String? caption(LessonItem item) {
      final scale = item.scale;
      if (scale != null) {
        final arrow = switch (scale.direction) {
          ScaleDirection.up => '↑',
          ScaleDirection.down => '↓',
          ScaleDirection.upDown => '↑↓',
        };
        return '${l10n.scaleType(scale.type)} $arrow';
      }
      if (widget.module == LessonModule.inversions) {
        return l10n.inversionCaption(item.chord.inversion);
      }
      if (item.numeral != null) {
        return '${item.numeral} · '
            '${pitchClassName(item.key ?? 0, _lesson.accidentalsFor(item))}';
      }
      return null;
    }

    final items = [
      for (final item in [_lesson.current, ..._lesson.upcoming])
        StaffItem(
          item.scale != null
              ? pitchClassName(item.scale!.root, _lesson.accidentalsFor(item))
              : item.chord.symbol(
                  _lesson.accidentalsFor(item),
                  showInversion:
                      widget.module == LessonModule.inversions ||
                      widget.module == LessonModule.slashChords,
                ),
          caption: caption(item),
        ),
    ];
    return Semantics(
      label:
          '${_isScales ? l10n.playTheScale : l10n.playTheChord}: '
          '${items.first.symbol}',
      value:
          '${l10n.statsCorrect(_lesson.correct)} · '
          '${l10n.statsWrong(_lesson.wrong)}',
      button: true,
      child: Tooltip(
        message: l10n.playChordTooltip,
        child: ChordStaff(
          items: items,
          advanceCount: _lesson.advanceCount,
          feedbackSerial: _lesson.feedback?.serial ?? 0,
          lastWasCorrect: _lesson.feedback?.result != AttemptResult.wrong,
          currentWrong: _lesson.wrongOnCurrent,
          onTapCurrent: _playCurrent,
        ),
      ),
    );
  }

  Widget _keyboard(BuildContext context, AppSettings settings) {
    final c = context.colors;
    final midi = context.watch<MidiService>();
    final mic = context.watch<MicService>();
    final marks = <int, KeyMark>{};
    void mark(int midiNote, KeyMark m) =>
        marks[midiNote] = (marks[midiNote] ?? const KeyMark()).merge(m);

    // What the microphone hears.
    if (_usesMic && mic.isListening && mic.levelDb >= settings.gateDb) {
      for (final n in mic.notes) {
        if (n.strength < 0.35) continue;
        // Shown in the octave(s) of the keyboard range only.
        if (n.midi >= settings.rangeLow && n.midi <= settings.rangeHigh) {
          mark(n.midi, KeyMark(fill: c.blue.withValues(alpha: 0.45)));
        }
      }
    }
    for (final h in _lesson.hints(
      low: settings.rangeLow,
      high: settings.rangeHigh,
      middleC: settings.middleC,
    )) {
      mark(
        h.midi,
        KeyMark(dot: c.red, label: h.label, faded: !h.primary, root: h.root),
      );
    }
    for (final n in midi.held) {
      mark(n, const KeyMark(fill: Color(0xFF64B5F6)));
    }
    final selectionColor = switch (_lesson.selectionResult) {
      AttemptResult.correct => c.green,
      AttemptResult.wrong => c.red,
      null => const Color(0xFF64B5F6),
    };
    for (final n in _lesson.selected) {
      mark(n, KeyMark(fill: selectionColor));
    }
    final wrongNote = _lesson.wrongNote;
    if (wrongNote != null) mark(wrongNote, KeyMark(fill: c.red));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.staffLine),
        ),
        child: PianoKeyboard(
          low: settings.rangeLow,
          high: settings.rangeHigh,
          marks: marks,
          aspect: 2.25,
          onKeyDown: (n) {
            _sound.playNotes([n], seconds: 1.0);
            _lesson.tapKey(n);
          },
        ),
      ),
    );
  }
}

class _MicButton extends StatelessWidget {
  const _MicButton();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mic = context.watch<MicService>();
    final (icon, color) = switch (mic.status) {
      MicStatus.listening => (Icons.mic_rounded, const Color(0xFFF44236)),
      MicStatus.starting => (Icons.mic_none_rounded, c.muted),
      _ => (Icons.mic_off_rounded, c.muted),
    };
    return IconButton(
      iconSize: 36,
      tooltip: context.l10n.micRecognition,
      icon: Icon(icon),
      color: color,
      onPressed: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const MicSettingsScreen())),
    );
  }
}

class _InputStatus extends StatelessWidget {
  const _InputStatus({required this.module});

  final LessonModule module;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final midi = context.watch<MidiService>();
    final mic = context.watch<MicService>();
    final settings = context.watch<AppSettings>();
    // Shown only when something needs the player's attention: the lesson
    // screen is otherwise just the staff and the keyboard.
    if (midi.connected != null) return const SizedBox.shrink();
    final (IconData, String)? problem = !module.supportsMicrophone
        ? (Icons.touch_app_rounded, l10n.inputMicNotHere)
        : settings.micEnabled && mic.status == MicStatus.denied
        ? (Icons.mic_off_rounded, l10n.inputMicDenied)
        : null;
    if (problem == null) return const SizedBox.shrink();
    final (icon, text) = problem;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: c.muted),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.muted, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
