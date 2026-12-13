/// Writes a synthetic piano-like chord as a mono 16-bit WAV, to inject into the
/// emulator's microphone (see inject.js).
///
/// `dart run tool/mic_inject/chord_wav.dart <out.wav> [midi,midi,...] [rate]`
///
/// Default: C major (48,52,55,60) at 48000 Hz, 3 s, peak around -6 dBFS.
library;

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln(
      'usage: dart run tool/mic_inject/chord_wav.dart <out.wav> [midi,...] [rate]',
    );
    exit(64);
  }
  final notes = args.length > 1
      ? [for (final n in args[1].split(',')) int.parse(n)]
      : [48, 52, 55, 60];
  final rate = args.length > 2 ? int.parse(args[2]) : 48000;
  File(args[0]).writeAsBytesSync(chordWav(notes, rate: rate));
}

Uint8List chordWav(List<int> notes, {int rate = 48000, double seconds = 3}) {
  final freqs = [for (final n in notes) 440 * pow(2, (n - 69) / 12)];
  final n = (rate * seconds).toInt();
  final b = ByteData(44 + n * 2);
  void tag(int offset, String s) {
    for (var i = 0; i < 4; i++) {
      b.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  tag(0, 'RIFF');
  b.setUint32(4, 36 + n * 2, Endian.little);
  tag(8, 'WAVE');
  tag(12, 'fmt ');
  b.setUint32(16, 16, Endian.little);
  b.setUint16(20, 1, Endian.little); // PCM
  b.setUint16(22, 1, Endian.little); // mono
  b.setUint32(24, rate, Endian.little);
  b.setUint32(28, rate * 2, Endian.little);
  b.setUint16(32, 2, Endian.little);
  b.setUint16(34, 16, Endian.little);
  tag(36, 'data');
  b.setUint32(40, n * 2, Endian.little);

  // Each note: 4 partials, sharp attack, exponential decay.
  final gain = 0.28 / notes.length;
  for (var i = 0; i < n; i++) {
    final t = i / rate;
    final env = exp(-1.2 * t) * min(1.0, t * 200);
    var v = 0.0;
    for (final f in freqs) {
      for (var h = 1; h <= 4; h++) {
        v += sin(2 * pi * f * h * t) / pow(h, 1.5);
      }
    }
    final s = (gain * env * v).clamp(-1.0, 1.0);
    b.setInt16(44 + i * 2, (s * 32767).round(), Endian.little);
  }
  return b.buffer.asUint8List();
}
