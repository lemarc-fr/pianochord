import 'dart:typed_data';

import 'mic_source_native.dart'
    if (dart.library.js_interop) 'mic_source_web.dart'
    as impl;

/// The microphone was refused by the user (or the browser).
class MicPermissionDenied implements Exception {
  const MicPermissionDenied();
}

/// Raw microphone audio: mono samples between -1 and 1.
abstract class MicSource {
  /// Starts recording and returns the sample rate. Throws [MicPermissionDenied].
  Future<int> start();

  Future<void> stop();

  /// Chunks of samples while recording.
  Stream<Float32List> get samples;

  factory MicSource() => impl.createMicSource();
}
