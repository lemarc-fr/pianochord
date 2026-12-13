import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../platform/midi_source.dart';
import '../services/mic_service.dart';
import '../services/midi_service.dart';
import '../state/settings.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'mic_settings_screen.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  @override
  void initState() {
    super.initState();
    // On the web this asks for MIDI access.
    context.read<MidiService>().refresh(autoConnect: true);
  }

  String? _error(AppLocalizations l10n, String? code) => switch (code) {
    null => null,
    'BLUETOOTH_OFF' => l10n.errorBluetoothOff,
    'PERMISSION_DENIED' => l10n.errorPermission,
    _ => l10n.errorConnect,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final midi = context.watch<MidiService>();
    final mic = context.watch<MicService>();
    final settings = context.watch<AppSettings>();
    final error = _error(l10n, midi.lastError);

    return Scaffold(
      appBar: AppBar(leading: const BackButton(), title: Text(l10n.devices)),
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              SectionHeader(icon: Icons.piano, title: l10n.midiDevices),
              if (!midi.available)
                _Info(
                  icon: Icons.warning_rounded,
                  color: c.red,
                  text: l10n.midiUnavailable,
                )
              else ...[
                if (midi.devices.isEmpty)
                  _Info(
                    icon: Icons.warning_rounded,
                    color: c.red,
                    title: l10n.noMidiDevice,
                    text: kIsWeb
                        ? l10n.noMidiDeviceHelpWeb
                        : l10n.noMidiDeviceHelp,
                  ),
                for (final d in midi.devices)
                  OptionBlock(
                    padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
                    child: Row(
                      children: [
                        Icon(
                          d.transport == MidiTransport.bluetooth
                              ? Icons.bluetooth_rounded
                              : Icons.usb_rounded,
                          color: d.connected ? c.accent : c.muted,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                d.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                d.connected
                                    ? '${l10n.transport(d.transport)} · ${l10n.connected}'
                                    : l10n.transport(d.transport),
                                style: TextStyle(
                                  color: d.connected ? c.green : c.muted,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        d.connected
                            ? TextButton(
                                onPressed: midi.disconnect,
                                child: Text(l10n.disconnect),
                              )
                            : FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: c.blue,
                                  foregroundColor: c.surface,
                                ),
                                onPressed: () => midi.connect(d.id),
                                child: Text(l10n.connect),
                              ),
                      ],
                    ),
                  ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      error,
                      style: TextStyle(color: c.red, fontSize: 15),
                    ),
                  ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    if (midi.supportsBluetoothScan)
                      PillChip(
                        label: midi.scanning
                            ? l10n.scanning
                            : l10n.scanBluetooth,
                        icon: midi.scanning
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.bluetooth_searching_rounded),
                        selected: false,
                        onTap: midi.scanning ? null : midi.scanBluetooth,
                      ),
                    PillChip(
                      label: l10n.refresh,
                      icon: const Icon(Icons.refresh_rounded),
                      selected: false,
                      onTap: () => midi.refresh(autoConnect: true),
                    ),
                  ],
                ),
              ],
              SectionHeader(
                icon: Icons.devices_other_rounded,
                title: l10n.otherInputs,
              ),
              OptionBlock(
                padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
                child: Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      settings.micEnabled
                          ? Icons.mic_rounded
                          : Icons.mic_off_rounded,
                      color: mic.isListening
                          ? const Color(0xFFF44236)
                          : c.muted,
                    ),
                    title: Text(
                      settings.micEnabled
                          ? l10n.micStatusOn
                          : l10n.micStatusOff,
                      style: const TextStyle(fontSize: 17),
                    ),
                    subtitle: midi.isConnected
                        ? Text(
                            l10n.micPausedMidi,
                            style: TextStyle(color: c.muted),
                          )
                        : null,
                    trailing: Icon(Icons.chevron_right_rounded, color: c.muted),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MicSettingsScreen(),
                      ),
                    ),
                  ),
                ),
              ),
              OptionBlock(
                child: Row(
                  children: [
                    Icon(Icons.touch_app_rounded, color: c.muted),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        l10n.onScreenAlways,
                        style: const TextStyle(fontSize: 17),
                      ),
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
}

class _Info extends StatelessWidget {
  const _Info({
    required this.icon,
    required this.color,
    required this.text,
    this.title,
  });

  final IconData icon;
  final Color color;
  final String text;
  final String? title;

  @override
  Widget build(BuildContext context) => OptionBlock(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    title!,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              Text(text, style: const TextStyle(fontSize: 15, height: 1.4)),
            ],
          ),
        ),
      ],
    ),
  );
}
