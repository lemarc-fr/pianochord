/// MIDI keyboards: device list, connection, and the keys held down.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../platform/midi_source.dart';

class MidiService extends ChangeNotifier {
  MidiService({MidiSource? source}) : _source = source ?? MidiSource();

  final MidiSource _source;
  StreamSubscription<MidiEvent>? _sub;
  final _notes = StreamController<MidiNote>.broadcast();

  bool available = false;
  bool scanning = false;
  List<MidiDeviceInfo> devices = const [];

  /// Keys currently held down on the connected keyboard.
  final Set<int> held = {};

  /// The last error code (see [MidiError.code]), shown by the Devices screen.
  String? lastError;

  Stream<MidiNote> get notes => _notes.stream;

  bool get supportsBluetoothScan => _source.supportsBluetoothScan;

  MidiDeviceInfo? get connected =>
      devices.where((d) => d.connected).firstOrNull;

  bool get isConnected => connected != null;

  /// On the web, listing devices asks the user for permission: it is done from the
  /// Devices screen only.
  Future<void> init() async {
    available = await _source.available;
    if (!available) return;
    _sub = _source.events.listen(_onEvent);
    if (!kIsWeb) await refresh(autoConnect: true);
  }

  Future<void> refresh({bool autoConnect = false}) async {
    if (!available) return;
    devices = await _source.devices();
    notifyListeners();
    if (autoConnect && !isConnected) {
      final usb = devices.where((d) => d.transport == MidiTransport.usb);
      if (usb.isNotEmpty) await connect(usb.first.id);
    }
  }

  void _onEvent(MidiEvent e) {
    switch (e) {
      case MidiNote():
        if (e.on) {
          held.add(e.note);
        } else {
          held.remove(e.note);
        }
        _notes.add(e);
        notifyListeners();
      case MidiDevicesChanged():
        refresh(autoConnect: true);
      case MidiDisconnected():
        held.clear();
        refresh();
      case MidiScanFinished():
        scanning = false;
        notifyListeners();
    }
  }

  Future<bool> connect(String id) async {
    lastError = null;
    try {
      await _source.connect(id);
      held.clear();
      await refresh();
      return true;
    } on MidiError catch (e) {
      lastError = e.code;
      notifyListeners();
      return false;
    }
  }

  Future<void> disconnect() async {
    try {
      await _source.disconnect();
    } on MidiError catch (e) {
      lastError = e.code;
    }
    held.clear();
    await refresh();
  }

  Future<void> scanBluetooth() async {
    lastError = null;
    try {
      scanning = true;
      notifyListeners();
      await _source.scanBluetooth();
    } on MidiError catch (e) {
      scanning = false;
      lastError = e.code;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _notes.close();
    super.dispose();
  }
}
