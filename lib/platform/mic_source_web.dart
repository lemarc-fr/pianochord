import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'mic_source.dart';

MicSource createMicSource() => WebMicSource();

/// Browser: getUserMedia + Web Audio (raw audio: no echo cancellation, noise
/// suppression or automatic gain).
class WebMicSource implements MicSource {
  final _controller = StreamController<Float32List>.broadcast();
  web.AudioContext? _context;
  web.MediaStream? _stream;
  web.ScriptProcessorNode? _node;
  web.MediaStreamAudioSourceNode? _source;

  @override
  Stream<Float32List> get samples => _controller.stream;

  @override
  Future<int> start() async {
    if (_context != null) return _context!.sampleRate.round();
    final constraints = web.MediaStreamConstraints(
      audio: {
        'echoCancellation': false,
        'noiseSuppression': false,
        'autoGainControl': false,
      }.jsify()!,
    );
    try {
      _stream = await web.window.navigator.mediaDevices
          .getUserMedia(constraints)
          .toDart;
    } catch (_) {
      throw const MicPermissionDenied();
    }
    final context = web.AudioContext();
    _context = context;
    final source = context.createMediaStreamSource(_stream!);
    final node = context.createScriptProcessor(4096, 1, 1);
    node.onaudioprocess = ((web.AudioProcessingEvent e) {
      final data = e.inputBuffer.getChannelData(0).toDart;
      _controller.add(Float32List.fromList(data));
    }).toJS;
    source.connect(node);
    // Chrome only processes nodes connected to the output (which stays silent).
    node.connect(context.destination);
    _source = source;
    _node = node;
    await context.resume().toDart;
    return context.sampleRate.round();
  }

  @override
  Future<void> stop() async {
    _node?.onaudioprocess = null;
    _source?.disconnect();
    _node?.disconnect();
    final tracks = _stream?.getTracks().toDart ?? const [];
    for (final t in tracks) {
      t.stop();
    }
    await _context?.close().toDart;
    _context = null;
    _stream = null;
    _node = null;
    _source = null;
  }
}
