import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/mic_service.dart';
import '../state/settings.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class MicSettingsScreen extends StatefulWidget {
  const MicSettingsScreen({super.key});

  @override
  State<MicSettingsScreen> createState() => _MicSettingsScreenState();
}

class _MicSettingsScreenState extends State<MicSettingsScreen> {
  late final MicService _mic = context.read<MicService>();
  bool _advanced = true;
  bool _calibrating = false;

  @override
  void initState() {
    super.initState();
    _mic.acquire();
  }

  @override
  void dispose() {
    _mic.release();
    super.dispose();
  }

  Future<void> _calibrate() async {
    final l10n = context.l10n;
    final phase = ValueNotifier<CalibrationPhase?>(null);
    setState(() => _calibrating = true);
    final dialog = showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.calibrating),
        content: ValueListenableBuilder<CalibrationPhase?>(
          valueListenable: phase,
          builder: (context, p, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              const LinearProgressIndicator(),
              const SizedBox(height: 18),
              Text(
                p == CalibrationPhase.play
                    ? l10n.calibratePlay
                    : l10n.calibrateQuiet,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 12),
              const _LevelMeter(),
            ],
          ),
        ),
      ),
    );
    final result = await _mic.calibrate((p) => phase.value = p);
    if (!mounted) return;
    Navigator.of(context).pop();
    await dialog;
    if (!mounted) return;
    setState(() => _calibrating = false);
    final text = result == null
        ? l10n.calibrateFailed
        : result.gateDb == null
        ? l10n.calibrateNoChord(result.noiseDb.toStringAsFixed(0))
        : l10n.calibrateDone(
            result.noiseDb.toStringAsFixed(0),
            result.gateDb!.toStringAsFixed(0),
          );
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final settings = context.watch<AppSettings>();
    final mic = context.watch<MicService>();
    final paused = mic.status == MicStatus.pausedForMidi;
    final enabled = settings.micEnabled && !paused;
    final acc = settings.lesson(LessonModule.chords).accidentals;
    final label = TextStyle(
      color: c.muted,
      fontSize: 14,
      height: 1.43,
      letterSpacing: 0.25,
    );
    const body = TextStyle(fontSize: 16, height: 1.5, letterSpacing: 0.5);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.surface,
        leading: const BackButton(),
        title: Text(l10n.micRecognition, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Row(
                  children: [
                    Expanded(child: Text(l10n.enableMic, style: body)),
                    Switch(
                      value: settings.micEnabled,
                      onChanged: paused ? null : (v) => settings.micEnabled = v,
                    ),
                  ],
                ),
              ),
              if (paused ||
                  mic.status == MicStatus.denied ||
                  mic.status == MicStatus.unavailable ||
                  !settings.micEnabled)
                _Notice(
                  text: paused
                      ? l10n.micPausedMidi
                      : !settings.micEnabled
                      ? l10n.micOff
                      : mic.status == MicStatus.denied
                      ? l10n.micDenied
                      : l10n.micUnavailable,
                  action:
                      (mic.status == MicStatus.denied ||
                              mic.status == MicStatus.unavailable) &&
                          settings.micEnabled
                      ? TextButton(
                          onPressed: mic.retry,
                          child: Text(l10n.retry),
                        )
                      : null,
                ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.blue,
                    side: BorderSide(color: c.toggleOff),
                  ),
                  icon: const Icon(Icons.auto_fix_high_rounded),
                  label: Text(l10n.autoCalibrate),
                  onPressed: enabled && !_calibrating ? _calibrate : null,
                ),
              ),
              const SizedBox(height: 28),
              Text(l10n.inputLevel, style: body),
              const SizedBox(height: 8),
              const _LevelMeter(),
              const SizedBox(height: 8),
              Divider(color: c.muted, height: 1),
              InkWell(
                onTap: () => setState(() => _advanced = !_advanced),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      Expanded(child: Text(l10n.advanced, style: body)),
                      Icon(
                        _advanced
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: c.blue,
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),
              if (_advanced) ...[
                Text(l10n.listening, style: body),
                const SizedBox(height: 16),
                Text(
                  l10n.sensitivity(settings.sensitivity.round()),
                  style: label,
                ),
                Slider(
                  min: 0,
                  max: 100,
                  divisions: 20,
                  value: settings.sensitivity,
                  onChanged: enabled ? (v) => settings.sensitivity = v : null,
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.minChordScore(settings.minScore.round()),
                  style: label,
                ),
                Slider(
                  min: 0,
                  max: 100,
                  divisions: 20,
                  value: settings.minScore,
                  onChanged: enabled ? (v) => settings.minScore = v : null,
                ),
                const SizedBox(height: 24),
                Text(l10n.candidateChords, style: body),
                const SizedBox(height: 8),
                if (mic.candidates.isEmpty)
                  Text(l10n.waitingForSound, style: label)
                else ...[
                  Text(
                    mic.candidates.first.score >= settings.minScore
                        ? mic.candidates.first.chord.symbol(acc)
                        : l10n.uncertain,
                    style: mic.candidates.first.score >= settings.minScore
                        ? TextStyle(
                            color: c.green,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          )
                        : label,
                  ),
                  const SizedBox(height: 12),
                  for (final cand in mic.candidates)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              cand.chord.symbol(acc),
                              style: label.copyWith(fontSize: 16),
                            ),
                          ),
                          Text(
                            '${cand.score.round()} / 100',
                            style: label.copyWith(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(child: Text(l10n.recognizedChords, style: body)),
                    TextButton(
                      onPressed: mic.recognized.isEmpty
                          ? null
                          : mic.clearRecognized,
                      child: Text(l10n.clear),
                    ),
                  ],
                ),
                if (mic.recognized.isEmpty)
                  Text(l10n.noRecognized, style: label)
                else
                  for (final r in mic.recognized.take(12))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              r.chord.symbol(acc),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${r.score.round()} / 100   '
                            '${TimeOfDay.fromDateTime(r.time).format(context)}',
                            style: label,
                          ),
                        ],
                      ),
                    ),
              ],
              const SizedBox(height: 24),
              Text(l10n.micFooter, style: label),
            ],
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: c.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, height: 1.43),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Input level from -80 to 0 dBFS. The rest of the bar is red while the sound is
/// below the level that counts (see the sensitivity), with a tick at that level.
class _LevelMeter extends StatelessWidget {
  const _LevelMeter();

  static const _floor = -80.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mic = context.watch<MicService>();
    final settings = context.watch<AppSettings>();
    final level = mic.isListening ? mic.levelDb : -120.0;
    final gate = settings.gateDb;
    double frac(double db) => ((db - _floor) / -_floor).clamp(0.0, 1.0);
    final heard = level >= gate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 12,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              return Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(
                      color: mic.isListening && !heard ? c.red : c.surface,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: w * frac(level),
                    child: ColoredBox(color: heard ? c.green : c.blue),
                  ),
                  Positioned(
                    left: (w * frac(gate) - 1.5).clamp(0, w - 3),
                    top: 0,
                    bottom: 0,
                    width: 3,
                    child: ColoredBox(color: c.accent),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Text(
          mic.isListening ? '${level.toStringAsFixed(1)} dBFS' : '— dBFS',
          style: TextStyle(
            color: c.muted,
            fontSize: 14,
            height: 1.43,
            letterSpacing: 0.25,
          ),
        ),
      ],
    );
  }
}
