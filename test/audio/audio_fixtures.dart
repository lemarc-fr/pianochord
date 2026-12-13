import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pianochord/audio/piano_synth.dart';

const testSampleRate = 44100;

/// Sounds like a phone microphone picking up a piano: deep bass rolled off (2nd-order
/// high-pass at [highPassHz]), some room noise at [noiseDb] below full scale.
Float64List phoneMic(
  Float64List x, {
  double highPassHz = 120,
  double noiseDb = -60,
  int sampleRate = testSampleRate,
  int seed = 1,
}) {
  final out = Float64List(x.length);
  // Biquad high-pass (RBJ cookbook), Q = 0.707.
  final w0 = 2 * math.pi * highPassHz / sampleRate;
  final alpha = math.sin(w0) / (2 * 0.7071);
  final cosw = math.cos(w0);
  final a0 = 1 + alpha;
  final b0 = (1 + cosw) / 2 / a0,
      b1 = -(1 + cosw) / a0,
      b2 = (1 + cosw) / 2 / a0;
  final a1 = -2 * cosw / a0, a2 = (1 - alpha) / a0;
  var x1 = 0.0, x2 = 0.0, y1 = 0.0, y2 = 0.0;
  final rnd = math.Random(seed);
  final noise = math.pow(10, noiseDb / 20).toDouble();
  for (var i = 0; i < x.length; i++) {
    final y = b0 * x[i] + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2;
    x2 = x1;
    x1 = x[i];
    y2 = y1;
    y1 = y;
    out[i] = y + noise * (rnd.nextDouble() * 2 - 1) * 1.7;
  }
  return out;
}

/// A chord as the microphone would hear it.
Float64List playedChord(
  List<int> notes, {
  int seed = 0,
  double duration = 1.2,
  double spread = 0.02,
  double noiseDb = -60,
}) {
  final rnd = math.Random(seed);
  final synth = PianoSynth(sampleRate: testSampleRate);
  final out = Float64List((duration * testSampleRate).round());
  for (var i = 0; i < notes.length; i++) {
    synth.addNote(
      out,
      notes[i],
      velocity: 0.35 + rnd.nextDouble() * 0.3,
      start: rnd.nextDouble() * spread,
      detuneCents: rnd.nextDouble() * 8 - 4,
      brightness: 0.7 + rnd.nextDouble() * 0.6,
      random: rnd,
    );
  }
  return phoneMic(out, noiseDb: noiseDb, seed: seed);
}

/// Samples [from]..[from]+[length] (or fewer at the end).
List<double> window(Float64List x, double fromSeconds, int length) {
  final start = (fromSeconds * testSampleRate).round();
  return x.sublist(start, math.min(x.length, start + length));
}
