import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pianochord/platform/mic_source_native.dart';

void main() {
  test('converts PCM bytes that start at an odd offset', () {
    // As the platform channel delivers a 4096-byte chunk: a view at offset 5.
    final buffer = Uint8List(5 + 6);
    final pcm = ByteData.sublistView(buffer, 5)
      ..setInt16(0, 16384, Endian.little)
      ..setInt16(2, -32768, Endian.little)
      ..setInt16(4, 0, Endian.little);
    final view = Uint8List.sublistView(buffer, 5);
    expect(view.offsetInBytes, 5);
    expect(pcm.lengthInBytes, 6);

    expect(pcm16ToSamples(view), [0.5, -1.0, 0.0]);
  });
}
