import 'dart:async';

import 'package:flutter/services.dart';

import 'midi_source.dart';

MidiSource createMidiSource() => NativeMidiSource();

/// Android: android.media.midi in MainActivity (MidiChannel.kt), USB and Bluetooth LE.
class NativeMidiSource implements MidiSource {
  static const _method = MethodChannel('pianochord/midi');
  static const _events = EventChannel('pianochord/midi/events');

  Stream<MidiEvent>? _stream;

  @override
  Future<bool> get available async {
    try {
      return await _method.invokeMethod<bool>('available') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  bool get supportsBluetoothScan => true;

  @override
  Stream<MidiEvent> get events => _stream ??= _events
      .receiveBroadcastStream()
      .map<MidiEvent?>((e) {
        if (e is! Map) return null;
        switch (e['event']) {
          case 'note':
            return MidiNote(
              e['note'] as int,
              e['velocity'] as int,
              on: e['on'] as bool,
            );
          case 'devices':
            return const MidiDevicesChanged();
          case 'disconnected':
            return const MidiDisconnected();
          case 'scanDone':
            return const MidiScanFinished();
        }
        return null;
      })
      .where((e) => e != null)
      .cast<MidiEvent>()
      .asBroadcastStream();

  @override
  Future<List<MidiDeviceInfo>> devices() async {
    try {
      final list = await _method.invokeListMethod<Map>('list') ?? const [];
      return [
        for (final d in list)
          MidiDeviceInfo(
            id: d['id'] as String,
            name: d['name'] as String,
            transport: switch (d['type']) {
              'usb' => MidiTransport.usb,
              'bluetooth' => MidiTransport.bluetooth,
              _ => MidiTransport.other,
            },
            connected: d['connected'] as bool? ?? false,
          ),
      ];
    } on MissingPluginException {
      return const [];
    }
  }

  Future<void> _call(String method, [Object? args]) async {
    try {
      await _method.invokeMethod<void>(method, args);
    } on PlatformException catch (e) {
      throw MidiError(e.code, e.message);
    } on MissingPluginException {
      throw const MidiError('UNAVAILABLE');
    }
  }

  @override
  Future<void> connect(String id) => _call('connect', {'id': id});

  @override
  Future<void> disconnect() => _call('disconnect');

  @override
  Future<void> scanBluetooth() => _call('scanBluetooth');
}
