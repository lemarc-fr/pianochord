import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../music/notes.dart';
import '../platform/midi_source.dart';
import '../services/midi_service.dart';
import '../state/settings.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/piano_keyboard.dart';

class PianoConfigScreen extends StatelessWidget {
  const PianoConfigScreen({super.key});

  static const lowest = 21; // A0
  static const highest = 108; // C8

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final settings = context.watch<AppSettings>();
    final midi = context.watch<MidiService>();
    final marks = <int, KeyMark>{
      settings.middleC: const KeyMark(fill: Color(0xFFB19903)),
      for (final n in midi.held) n: const KeyMark(fill: Color(0xFF64B5F6)),
    };
    String rangeLabel(int lo, int hi) =>
        '${noteName(lo)} ($lo) - ${noteName(hi)} ($hi)';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(l10n.pianoConfiguration),
      ),
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(8, 114, 8, 32),
            children: [
              PianoKeyboard(
                low: settings.rangeLow,
                high: settings.rangeHigh,
                marks: marks,
                height: 72,
                flat: true,
              ),
              const SizedBox(height: 123),
              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.surface,
                    foregroundColor: c.blue,
                    elevation: 1,
                  ),
                  icon: const Icon(Icons.auto_fix_high_rounded),
                  label: Text(l10n.autoSetup),
                  onPressed: () => _autoSetup(context),
                ),
              ),
              const SizedBox(height: 114),
              Center(
                child: Text(
                  l10n.selectRange,
                  style: const TextStyle(fontSize: 22, height: 1.27),
                ),
              ),
              RangeSlider(
                inactiveColor: c.blue.withValues(alpha: 0.35),
                min: lowest.toDouble(),
                max: highest.toDouble(),
                divisions: highest - lowest,
                values: RangeValues(
                  settings.rangeLow.toDouble(),
                  settings.rangeHigh.toDouble(),
                ),
                onChanged: (v) {
                  final lo = v.start.round(), hi = v.end.round();
                  if (hi - lo >= 12) settings.setRange(lo, hi);
                },
              ),
              Center(
                child: Text(
                  rangeLabel(settings.rangeLow, settings.rangeHigh),
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  l10n.selectMiddleC,
                  style: const TextStyle(fontSize: 22, height: 1.27),
                ),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTickMarkColor: Colors.transparent,
                  inactiveTickMarkColor: Colors.transparent,
                ),
                child: Slider(
                  min: 24,
                  max: 96,
                  divisions: 6,
                  value: settings.middleC.toDouble().clamp(24, 96),
                  onChanged: (v) => settings.middleC = (v / 12).round() * 12,
                ),
              ),
              Center(
                child: Text(
                  l10n.middleCValue(
                    noteName(settings.middleC),
                    settings.middleC,
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _autoSetup(BuildContext context) async {
    final l10n = context.l10n;
    final midi = context.read<MidiService>();
    final settings = context.read<AppSettings>();
    if (!midi.isConnected) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.autoSetupNeedsMidi)));
      return;
    }
    final range = await showDialog<(int, int)>(
      context: context,
      builder: (_) => _AutoSetupDialog(notes: midi.notes),
    );
    if (range == null || !context.mounted) return;
    final (lo, hi) = range;
    settings.setRange(lo, hi);
    if (settings.middleC < lo || settings.middleC + 12 > hi) {
      settings.middleC = (((lo + hi) / 2) / 12).floor() * 12;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.autoSetupDone('${noteName(lo)} ($lo) - ${noteName(hi)} ($hi)'),
        ),
      ),
    );
  }
}

/// Waits for the lowest key, then the highest.
class _AutoSetupDialog extends StatefulWidget {
  const _AutoSetupDialog({required this.notes});

  final Stream<MidiNote> notes;

  @override
  State<_AutoSetupDialog> createState() => _AutoSetupDialogState();
}

class _AutoSetupDialogState extends State<_AutoSetupDialog> {
  StreamSubscription<MidiNote>? _sub;
  int? _lowest;

  @override
  void initState() {
    super.initState();
    _sub = widget.notes.where((n) => n.on).listen((n) {
      if (_lowest == null) {
        setState(() => _lowest = n.note);
      } else if (n.note != _lowest) {
        final lo = n.note < _lowest! ? n.note : _lowest!;
        final hi = n.note < _lowest! ? _lowest! : n.note;
        if (hi - lo >= 12 && mounted) Navigator.of(context).pop((lo, hi));
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.autoSetup),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.piano, size: 48, color: context.colors.blue),
          const SizedBox(height: 16),
          Text(
            _lowest == null ? l10n.autoSetupLowest : l10n.autoSetupHighest,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          if (_lowest != null) ...[
            const SizedBox(height: 8),
            Text(
              '${noteName(_lowest!)} ($_lowest)',
              style: TextStyle(color: context.colors.muted),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
