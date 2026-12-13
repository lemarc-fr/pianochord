import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'mic_source.dart';

MicSource createMicSource() => NativeMicSource();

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
      if (data is Uint8List) {
        final pcm = data.buffer.asInt16List(
          data.offsetInBytes,
          data.lengthInBytes ~/ 2,
        );
        final out = Float32List(pcm.length);
        for (var i = 0; i < pcm.length; i++) {
          out[i] = pcm[i] / 32768.0;
        }
        _controller.add(out);
      }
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
