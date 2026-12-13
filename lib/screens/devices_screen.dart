import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../platform/midi_source.dart';
import '../services/midi_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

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
    final error = _error(l10n, midi.lastError);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(l10n.devices),
      ),
      body: SafeArea(
        child: PageWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (midi.available)
                midi.supportsBluetoothScan
                    ? _SearchTile(
                        icon: Icons.bluetooth,
                        title: l10n.bluetoothMidi,
                        help: l10n.bluetoothScanHelp,
                        action: midi.scanning ? l10n.scanning : l10n.scan,
                        onAction: midi.scanning ? null : midi.scanBluetooth,
                      )
                    : _SearchTile(
                        icon: Icons.usb,
                        title: l10n.usbMidi,
                        help: kIsWeb
                            ? l10n.noMidiDeviceHelpWeb
                            : l10n.usbRefreshHelp,
                        action: l10n.refresh,
                        onAction: () => midi.refresh(autoConnect: true),
                      ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    error,
                    style: TextStyle(color: c.red, fontSize: 14),
                  ),
                ),
              Expanded(
                child: !midi.available || midi.devices.isEmpty
                    ? _EmptyState(
                        title: midi.available
                            ? l10n.noMidiDevicesFound
                            : l10n.midiUnavailable,
                        text: midi.available ? l10n.connectMidiDevice : null,
                      )
                    : ListView(
                        padding: const EdgeInsets.only(bottom: 24),
                        children: [
                          for (final d in midi.devices)
                            ListTile(
                              leading: Icon(
                                d.transport == MidiTransport.bluetooth
                                    ? Icons.bluetooth
                                    : Icons.usb,
                                color: d.connected ? c.accent : c.muted,
                              ),
                              title: Text(d.name),
                              subtitle: Text(
                                d.connected
                                    ? '${l10n.transport(d.transport)} · '
                                          '${l10n.connected}'
                                    : l10n.transport(d.transport),
                                style: TextStyle(
                                  color: d.connected ? c.green : c.muted,
                                ),
                              ),
                              trailing: d.connected
                                  ? TextButton(
                                      onPressed: midi.disconnect,
                                      child: Text(l10n.disconnect),
                                    )
                                  : TextButton(
                                      onPressed: () => midi.connect(d.id),
                                      child: Text(l10n.connect),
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

/// "Bluetooth MIDI — put your device in pairing mode… — Scan".
class _SearchTile extends StatelessWidget {
  const _SearchTile({
    required this.icon,
    required this.title,
    required this.help,
    required this.action,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String help;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 9, 24, 8),
      child: Row(
        children: [
          Icon(icon, color: c.text),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    letterSpacing: 0.15,
                  ),
                ),
                Text(
                  help,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.43,
                    letterSpacing: 0.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    );
  }
}

/// Large faded message in the middle of the page.
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, this.text});

  final String title;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.piano, size: 64, color: c.muted),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 32, height: 1.25, color: c.muted),
            ),
            if (text != null) ...[
              const SizedBox(height: 8),
              Text(
                text!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, height: 1.33, color: c.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
