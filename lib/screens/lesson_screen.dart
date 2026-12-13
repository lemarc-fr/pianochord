import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../audio/chord_detector.dart';
import '../l10n/l10n.dart';
import '../music/notes.dart';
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
  StreamSubscription<MidiNote>? _midiSub;

  bool get _usesMic => widget.module.supportsMicrophone;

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
      _micSub = _mic.detections.listen((d) {
        if (_isVisible) _lesson.micDetection(d);
      });
    }
    _midiSub = _midi.notes.listen((n) {
      if (!_isVisible) return;
      if (n.on) _sound.playNotes([n.note], seconds: 1.0);
      _lesson.midiNotesChanged(_midi.held);
    });
    keepScreenOn(true);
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
    _midiSub?.cancel();
    if (_usesMic) _mic.release();
    _mic.target = null;
    _lesson.dispose();
    keepScreenOn(false);
    super.dispose();
  }

  void _playCurrent() {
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
          icon: const Icon(Icons.chevron_left_rounded, size: 40),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        titleSpacing: 0,
        title: Text(l10n.playTheChord, overflow: TextOverflow.ellipsis),
        actions: [
          if (_usesMic) const _MicButton(),
          IconButton(
            iconSize: 30,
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
            iconSize: 30,
            tooltip: l10n.pianoConfiguration,
            icon: const Icon(Icons.piano),
            color: c.muted,
            onPressed: () => _push(const PianoConfigScreen()),
          ),
          IconButton(
            iconSize: 30,
            tooltip: l10n.lessonSettings,
            icon: const Icon(Icons.settings_rounded),
            color: c.muted,
            onPressed: () => _push(LessonSettingsScreen(module: widget.module)),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _lesson,
          builder: (context, _) => Column(
            children: [
              const Spacer(flex: 2),
              _staff(context),
              const SizedBox(height: 8),
              _Stats(lesson: _lesson),
              const Spacer(flex: 3),
              _keyboard(context, settings),
              const SizedBox(height: 14),
              _InputStatus(module: widget.module),
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _staff(BuildContext context) {
    final l10n = context.l10n;
    String? caption(LessonItem item) {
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
          item.chord.symbol(
            _lesson.accidentalsFor(item),
            showInversion: widget.module == LessonModule.inversions,
          ),
          caption: caption(item),
        ),
    ];
    return Semantics(
      label: '${l10n.playTheChord}: ${items.first.symbol}',
      button: true,
      child: Tooltip(
        message: l10n.playChordTooltip,
        child: ChordStaff(
          items: items,
          advanceCount: _lesson.advanceCount,
          feedbackSerial: _lesson.feedback?.serial ?? 0,
          lastWasCorrect: _lesson.feedback?.result != AttemptResult.wrong,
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
      mark(h.midi, KeyMark(dot: c.red, label: h.label, faded: !h.primary));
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: c.keyboardBorder, width: 1.5),
        ),
        child: PianoKeyboard(
          low: settings.rangeLow,
          high: settings.rangeHigh,
          marks: marks,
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
      iconSize: 32,
      tooltip: context.l10n.micRecognition,
      icon: Icon(icon),
      color: color,
      onPressed: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const MicSettingsScreen())),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.lesson});

  final LessonController lesson;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final style = TextStyle(
      color: c.muted,
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );
    Widget stat(IconData icon, Color color, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Text(text, style: style),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 14,
        children: [
          stat(
            Icons.check_circle_rounded,
            c.green,
            l10n.statsCorrect(lesson.correct),
          ),
          stat(Icons.cancel_rounded, c.red, l10n.statsWrong(lesson.wrong)),
          if (lesson.streak >= 3)
            stat(
              Icons.local_fire_department_rounded,
              c.accent,
              l10n.statsStreak(lesson.streak),
            ),
          TextButton(
            onPressed: lesson.skip,
            style: TextButton.styleFrom(foregroundColor: c.muted),
            child: Text(l10n.skip),
          ),
        ],
      ),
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
    final device = midi.connected;
    final (IconData icon, String text) = device != null
        ? (
            device.transport == MidiTransport.bluetooth
                ? Icons.bluetooth_connected_rounded
                : Icons.usb_rounded,
            l10n.inputMidi(device.name),
          )
        : !module.supportsMicrophone
        ? (Icons.touch_app_rounded, l10n.inputMicNotHere)
        : !settings.micEnabled
        ? (Icons.touch_app_rounded, l10n.inputMicOff)
        : switch (mic.status) {
            MicStatus.listening => (
              Icons.graphic_eq_rounded,
              l10n.inputListening,
            ),
            MicStatus.starting => (
              Icons.mic_none_rounded,
              l10n.inputMicStarting,
            ),
            MicStatus.denied => (Icons.mic_off_rounded, l10n.inputMicDenied),
            _ => (Icons.touch_app_rounded, l10n.inputTapKeys),
          };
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
              style: TextStyle(color: c.muted, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
