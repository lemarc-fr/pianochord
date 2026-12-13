import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'mic_source.dart';

MicSource createMicSource() => NativeMicSource();

/// 16-bit little-endian PCM bytes to samples between -1 and 1.
///
/// The channel hands over a view into its message buffer, which can start at an odd
/// byte (5 for a 4096-byte chunk): read through [ByteData], which accepts any offset,
/// not an Int16List view, which throws there.
Float32List pcm16ToSamples(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final out = Float32List(bytes.lengthInBytes ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = data.getInt16(2 * i, Endian.little) / 32768.0;
  }
  return out;
}

/// Android: AudioRecord in MainActivity (MicrophoneChannel.kt), 16-bit PCM chunks.
class NativeMicSource implements MicSource {
  static const _method = MethodChannel('pianochord/mic');
  static const _events = EventChannel('pianochord/mic/samples');

  final _controller = StreamController<Float32List>.broadcast();
  StreamSubscription<dynamic>? _sub;

  @override
  Stream<Float32List> get samples => _controller.stream;

  @override
  Future<int> start() async {
    _sub ??= _events.receiveBroadcastStream().listen((data) {
      if (data is Uint8List) _controller.add(pcm16ToSamples(data));
    });
    try {
      final rate = await _method.invokeMethod<int>('start');
      return rate ?? 44100;
    } on PlatformException catch (e) {
      if (e.code == 'PERMISSION_DENIED') throw const MicPermissionDenied();
      rethrow;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _method.invokeMethod<void>('stop');
    } on MissingPluginException {
      // Not on Android (tests, desktop).
    }
    await _sub?.cancel();
    _sub = null;
  }
}
