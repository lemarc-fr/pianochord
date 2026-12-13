import 'midi_source_native.dart'
    if (dart.library.js_interop) 'midi_source_web.dart'
    as impl;

enum MidiTransport { usb, bluetooth, other }

/// A MIDI keyboard the app can listen to.
class MidiDeviceInfo {
  const MidiDeviceInfo({
    required this.id,
    required this.name,
    required this.transport,
    this.connected = false,
  });

  final String id;
  final String name;
  final MidiTransport transport;
  final bool connected;
}

/// What a MIDI source reports.
sealed class MidiEvent {
  const MidiEvent();
}

class MidiNote extends MidiEvent {
  const MidiNote(this.note, this.velocity, {required this.on});

  final int note;
  final int velocity;
  final bool on;
}

/// The device list changed (plugged, unplugged, found by a Bluetooth scan).
class MidiDevicesChanged extends MidiEvent {
  const MidiDevicesChanged();
}

/// The connected device went away.
class MidiDisconnected extends MidiEvent {
  const MidiDisconnected();
}

class MidiScanFinished extends MidiEvent {
  const MidiScanFinished();
}

class MidiError implements Exception {
  const MidiError(this.code, [this.message]);

  /// PERMISSION_DENIED, BLUETOOTH_OFF, UNAVAILABLE, NOT_FOUND, OPEN_FAILED…
  final String code;
  final String? message;

  @override
  String toString() => 'MidiError($code, $message)';
}

abstract class MidiSource {
  /// False when the device has no MIDI support at all.
  Future<bool> get available;

  /// Whether Bluetooth MIDI keyboards can be searched from the app.
  bool get supportsBluetoothScan;

  Future<List<MidiDeviceInfo>> devices();

  /// Throws [MidiError].
  Future<void> connect(String id);

  Future<void> disconnect();

  /// Searches Bluetooth MIDI keyboards for a few seconds. Throws [MidiError].
  Future<void> scanBluetooth();

  Stream<MidiEvent> get events;

  factory MidiSource() => impl.createMidiSource();
}
