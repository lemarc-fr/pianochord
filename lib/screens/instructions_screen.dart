import 'package:flutter/material.dart';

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
          icon: const Icon(Icons.chevron_left_rounded, size: 40),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(l10n.instructions),
        actions: [
          IconButton(
            icon: const Icon(Icons.close_rounded, size: 32),
            tooltip: l10n.close,
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
          ),
        ],
      ),
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            children: [
              Text(
                l10n.howToPlay,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 12),
              Text(l10n.tapOption, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 26),
              Wrap(
                spacing: 14,
                runSpacing: 14,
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
                      selected: _kind == kind,
                      onTap: () => setState(() {
                        _kind = kind;
                        _expanded = false;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 26),
              Container(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(
                    color: c.text.withValues(alpha: 0.9),
                    width: 1.2,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      content.title,
                      style: TextStyle(
                        fontSize: 30,
                        color: c.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      content.body,
                      style: const TextStyle(
                        fontSize: 17,
                        height: 1.6,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 22),
                    AspectRatio(
                      aspectRatio: 1.25,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: CustomPaint(painter: InputIllustration(_kind)),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Divider(color: c.muted.withValues(alpha: 0.6), height: 1),
                    InkWell(
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 22),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.more,
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                            Icon(
                              _expanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: _expanded ? c.blue : c.text,
                              size: 30,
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
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: c.blue,
                        foregroundColor: c.surface,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 18,
                        ),
                        textStyle: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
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
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < content.steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: c.blue,
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      color: c.surface,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    content.steps[i],
                    style: TextStyle(
                      fontSize: 16.5,
                      height: 1.5,
                      letterSpacing: 0.3,
                      color: c.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: c.red,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            content.note,
            style: const TextStyle(
              fontSize: 16.5,
              height: 1.5,
              letterSpacing: 0.3,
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
