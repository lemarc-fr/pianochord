import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/illustrations.dart';

class InstructionsScreen extends StatefulWidget {
  const InstructionsScreen({super.key, this.initial = InputKind.microphone});

  final InputKind initial;

  @override
  State<InstructionsScreen> createState() => _InstructionsScreenState();
}

class _InstructionsScreenState extends State<InstructionsScreen> {
  late InputKind _kind = widget.initial;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final content = _content(l10n);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(l10n.instructions),
        actions: [
          IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: l10n.close,
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
          ),
        ],
      ),
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            children: [
              Text(
                l10n.howToPlay,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  height: 1.29,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.tapOption,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 27),
              Wrap(
                spacing: 12,
                runSpacing: 18,
                children: [
                  for (final (kind, icon, label) in [
                    (InputKind.usb, Icons.usb_rounded, l10n.usbMidi),
                    (
                      InputKind.bluetooth,
                      Icons.bluetooth_rounded,
                      l10n.bluetoothMidi,
                    ),
                    (InputKind.microphone, Icons.mic_rounded, l10n.microphone),
                    (InputKind.onScreen, Icons.piano, l10n.onScreenKeyboard),
                  ])
                    PillChip(
                      label: label,
                      icon: Icon(icon),
                      height: 42,
                      selected: _kind == kind,
                      onTap: () => setState(() {
                        _kind = kind;
                        _expanded = false;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 27),
              Container(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(23),
                  border: Border.all(color: c.text),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      content.title,
                      style: TextStyle(
                        fontSize: 24,
                        height: 1.33,
                        color: c.muted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      content.body,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    AspectRatio(
                      aspectRatio: 1.15,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: CustomPaint(painter: InputIllustration(_kind)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.more,
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.5,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            Icon(
                              _expanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: _expanded ? c.blue : c.text,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      alignment: Alignment.topCenter,
                      child: _expanded
                          ? _details(context, content)
                          : const SizedBox(width: double.infinity),
                    ),
                    const SizedBox(height: 21),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: c.blue,
                        foregroundColor: c.surface,
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(l10n.chooseLesson),
                      onPressed: () =>
                          Navigator.of(context).popUntil((r) => r.isFirst),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _details(BuildContext context, _Content content) {
    final l10n = context.l10n;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.setUpSteps,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < content.steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: c.blue,
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      color: c.surface,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    content.steps[i],
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.43,
                      letterSpacing: 0.25,
                      color: c.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.red,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            content.note,
            style: const TextStyle(
              fontSize: 14,
              height: 1.43,
              letterSpacing: 0.25,
              color: Color(0xFFF3D2CF),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Divider(color: c.muted.withValues(alpha: 0.6), height: 1),
      ],
    );
  }

  _Content _content(AppLocalizations l10n) => switch (_kind) {
    InputKind.usb => _Content(l10n.usbTitle, l10n.usbBody, [
      l10n.usbStep1,
      l10n.usbStep2,
      l10n.usbStep3,
    ], l10n.usbNote),
    InputKind.bluetooth => _Content(l10n.btTitle, l10n.btBody, [
      l10n.btStep1,
      l10n.btStep2,
      l10n.btStep3,
    ], l10n.btNote),
    InputKind.microphone => _Content(l10n.micTitle, l10n.micBody, [
      l10n.micStep1,
      l10n.micStep2,
      l10n.micStep3,
    ], l10n.micNote),
    InputKind.onScreen => _Content(l10n.screenTitle, l10n.screenBody, [
      l10n.screenStep1,
      l10n.screenStep2,
      l10n.screenStep3,
    ], l10n.screenNote),
  };
}

class _Content {
  const _Content(this.title, this.body, this.steps, this.note);

  final String title;
  final String body;
  final List<String> steps;
  final String note;
}
