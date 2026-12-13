import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'midi_source.dart';

MidiSource createMidiSource() => WebMidiSource();

/// Browser: Web MIDI (Chrome, Edge, Firefox). Bluetooth keyboards must be paired with
/// the system first; they then show up like USB ones.
class WebMidiSource implements MidiSource {
  final _controller = StreamController<MidiEvent>.broadcast();
  web.MIDIAccess? _access;
  web.MIDIInput? _input;
  String? _connectedId;

  @override
  Future<bool> get available async =>
      web.window.navigator.has('requestMIDIAccess');

  @override
  bool get supportsBluetoothScan => false;

  @override
  Stream<MidiEvent> get events => _controller.stream;

  Future<web.MIDIAccess?> _ensureAccess() async {
    if (_access != null) return _access;
    if (!await available) return null;
    try {
      final access = await web.window.navigator.requestMIDIAccess().toDart;
      access.onstatechange = ((web.Event _) {
        if (_connectedId != null &&
            _inputs(access).every((i) => i.id != _connectedId)) {
          _connectedId = null;
          _input = null;
          _controller.add(const MidiDisconnected());
        }
        _controller.add(const MidiDevicesChanged());
      }).toJS;
      _access = access;
    } catch (_) {
      return null;
    }
    return _access;
  }

  List<web.MIDIInput> _inputs(web.MIDIAccess access) {
    final result = <web.MIDIInput>[];
    access.inputs.callMethod<JSAny?>(
      'forEach'.toJS,
      ((web.MIDIInput input, JSAny? key) {
        result.add(input);
      }).toJS,
    );
    return result;
  }

  @override
  Future<List<MidiDeviceInfo>> devices() async {
    final access = await _ensureAccess();
    if (access == null) return const [];
    return [
      for (final i in _inputs(access))
        MidiDeviceInfo(
          id: i.id,
          name: (i.name ?? '').isEmpty ? 'MIDI' : i.name!,
          transport: MidiTransport.usb,
          connected: i.id == _connectedId,
        ),
    ];
  }

  @override
  Future<void> connect(String id) async {
    final access = await _ensureAccess();
    if (access == null) throw const MidiError('UNAVAILABLE');
    final input = _inputs(access).where((i) => i.id == id).firstOrNull;
    if (input == null) throw const MidiError('NOT_FOUND');
    await disconnect();
    input.onmidimessage = ((web.MIDIMessageEvent e) {
      final data = e.data?.toDart;
      if (data == null || data.length < 3) return;
      final cmd = data[0] & 0xF0;
      if (cmd == 0x90 && data[2] > 0) {
        _controller.add(MidiNote(data[1], data[2], on: true));
      } else if (cmd == 0x80 || cmd == 0x90) {
        _controller.add(MidiNote(data[1], 0, on: false));
      }
    }).toJS;
    _input = input;
    _connectedId = id;
    _controller.add(const MidiDevicesChanged());
  }

  @override
  Future<void> disconnect() async {
    _input?.onmidimessage = null;
    _input = null;
    _connectedId = null;
  }

  @override
  Future<void> scanBluetooth() async => throw const MidiError('UNAVAILABLE');
}
