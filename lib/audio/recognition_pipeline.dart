import 'dart:typed_data';

import 'chord_analyzer.dart';
import 'chord_detector.dart';

/// Microphone samples in, chord attempts out: keeps the most recent audio window and
/// analyzes it every [hopSize] samples (about 46 ms).
class RecognitionPipeline {
  RecognitionPipeline({required this.sampleRate, ChordDetector? detector})
    : analyzer = ChordAnalyzer(sampleRate: sampleRate),
      detector = detector ?? ChordDetector(),
      hopSize = (sampleRate * 0.046).round() {
    _buffer = Float64List(analyzer.fftSize);
  }

  final int sampleRate;
  final ChordAnalyzer analyzer;
  final ChordDetector detector;
  final int hopSize;
  late final Float64List _buffer;
  int _pending = 0;

  /// The latest analysis.
  ChordAnalysis? last;

  /// Adds samples (-1..1). Calls [onFrame] after each analysis and returns the chord
  /// attempts completed in this chunk.
  List<ChordDetection> addSamples(
    List<double> samples, {
    void Function(ChordAnalysis analysis)? onFrame,
  }) {
    final detections = <ChordDetection>[];
    final n = _buffer.length;
    var i = 0;
    while (i < samples.length) {
      final take = (hopSize - _pending).clamp(0, samples.length - i);
      // Shift left and append.
      _buffer.setRange(0, n - take, _buffer, take);
      for (var j = 0; j < take; j++) {
        _buffer[n - take + j] = samples[i + j];
      }
      i += take;
      _pending += take;
      if (_pending >= hopSize) {
        _pending = 0;
        // Below the gate the spectrum is not needed.
        final a = analyzer.analyze(_buffer, gateDb: detector.gateDb - 6);
        last = a;
        final d = detector.process(a);
        onFrame?.call(a);
        if (d != null) detections.add(d);
      }
    }
    return detections;
  }

  void reset() {
    _buffer.fillRange(0, _buffer.length, 0);
    _pending = 0;
    detector.reset();
  }
}
