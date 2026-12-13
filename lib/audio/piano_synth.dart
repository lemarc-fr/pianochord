/// A small additive piano-like synthesizer: the app's sound, and test audio for the
/// chord recognizer (stretched partials, hammer position, faster decay of high partials).
library;

import 'dart:math' as math;
import 'dart:typed_data';

class PianoSynth {
  PianoSynth({this.sampleRate = 22050});

  final int sampleRate;

  /// One note, [duration] seconds long, peak about [velocity].
  Float64List note(
    int midi, {
    double duration = 1.6,
    double velocity = 0.8,
    double detuneCents = 0,
    math.Random? random,
  }) {
    final out = Float64List((duration * sampleRate).round());
    addNote(
      out,
      midi,
      velocity: velocity,
      detuneCents: detuneCents,
      random: random,
    );
    return out;
  }

  /// Several notes struck together (with up to [spread] seconds between them).
  Float64List chord(
    List<int> notes, {
    double duration = 1.6,
    double velocity = 0.6,
    double spread = 0,
    math.Random? random,
  }) {
    final out = Float64List((duration * sampleRate).round());
    for (var i = 0; i < notes.length; i++) {
      final delay = notes.length > 1 ? spread * i / (notes.length - 1) : 0.0;
      addNote(out, notes[i], velocity: velocity, start: delay, random: random);
    }
    return out;
  }

  /// Mixes a note into [out], starting at [start] seconds.
  void addNote(
    Float64List out,
    int midi, {
    double velocity = 0.6,
    double start = 0,
    double detuneCents = 0,
    double brightness = 1,
    math.Random? random,
  }) {
    final rnd = random ?? math.Random(midi);
    final f0 = 440.0 * math.pow(2, (midi - 69 + detuneCents / 100) / 12.0);
    // String stiffness grows towards the treble.
    final b = 0.00025 * math.pow(2, (midi - 60) / 18.0);
    final nyquist = sampleRate / 2;
    final startIndex = (start * sampleRate).round();
    final attack = (0.004 * sampleRate).round();
    final pitchFactor = math.sqrt(f0 / 261.6);

    for (var h = 1; h <= 24; h++) {
      final fh = h * f0 * math.sqrt(1 + b * h * h);
      if (fh >= nyquist * 0.95) break;
      // Hammer strikes at 1/7 of the string: partials near multiples of 7 are weak.
      final hammer = math.sin(math.pi * h / 7).abs() * 0.85 + 0.15;
      var amp = hammer / math.pow(h, 1.1) * brightness;
      amp /= 1 + math.pow(fh / 3500, 2);
      // Deep notes have weak fundamentals compared with their partials.
      if (h == 1 && f0 < 150) {
        amp *= 0.35 + 0.65 * (f0 - 30).clamp(0, 120) / 120;
      }
      final decay = (0.7 + 0.35 * h) * pitchFactor;
      final phase = rnd.nextDouble() * 2 * math.pi;
      final w = 2 * math.pi * fh / sampleRate;
      // Sine by rotation and exponential decay by multiplication: no sin/exp per sample.
      final cw = math.cos(w), sw = math.sin(w);
      var c = math.cos(phase), s = math.sin(phase);
      final k = math.exp(-decay / sampleRate);
      var decayed = velocity * 0.25 * amp;
      final stop = decayed * 1e-4;
      for (var i = 0; i + startIndex < out.length; i++) {
        if (decayed < stop) break;
        out[i + startIndex] +=
            (i < attack ? decayed * i / attack : decayed) * s;
        final c2 = c * cw - s * sw;
        s = s * cw + c * sw;
        c = c2;
        decayed *= k;
      }
    }
  }

  /// 16-bit mono WAV file bytes.
  Uint8List toWav(Float64List samples) {
    var peak = 0.0;
    for (final s in samples) {
      peak = math.max(peak, s.abs());
    }
    final gain = peak > 0.95 ? 0.95 / peak : 1.0;
    final data = ByteData(44 + samples.length * 2);
    void str(int o, String s) {
      for (var i = 0; i < s.length; i++) {
        data.setUint8(o + i, s.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    data.setUint32(4, 36 + samples.length * 2, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    data.setUint32(16, 16, Endian.little);
    data.setUint16(20, 1, Endian.little);
    data.setUint16(22, 1, Endian.little);
    data.setUint32(24, sampleRate, Endian.little);
    data.setUint32(28, sampleRate * 2, Endian.little);
    data.setUint16(32, 2, Endian.little);
    data.setUint16(34, 16, Endian.little);
    str(36, 'data');
    data.setUint32(40, samples.length * 2, Endian.little);
    for (var i = 0; i < samples.length; i++) {
      final v = (samples[i] * gain * 32767).round().clamp(-32768, 32767);
      data.setInt16(44 + i * 2, v, Endian.little);
    }
    return data.buffer.asUint8List();
  }
}
