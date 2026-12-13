/// Plays piano notes and chords (synthesized, see PianoSynth).
library;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../audio/piano_synth.dart';
import '../state/settings.dart';

class SoundService {
  SoundService({required this.settings, this.onPlay});

  final AppSettings settings;

  /// Called before a sound plays, with its length (the microphone ignores it).
  void Function(Duration length)? onPlay;

  final _synth = PianoSynth(sampleRate: 22050);
  final _cache = <String, Uint8List>{};
  final _players = <AudioPlayer>[];
  int _next = 0;
  bool _configured = false;

  Future<void> playNotes(List<int> notes, {double seconds = 1.2}) async {
    if (!settings.soundOn || notes.isEmpty) return;
    final key = '${notes.join(',')}/$seconds';
    var bytes = _cache.remove(key);
    bytes ??= _synth.toWav(
      _synth.chord(
        notes,
        duration: seconds,
        velocity: notes.length > 1 ? 0.55 : 0.8,
        spread: notes.length > 1 ? 0.03 : 0,
      ),
    );
    _cache[key] = bytes; // Most recent last.
    if (_cache.length > 64) _cache.remove(_cache.keys.first);

    try {
      if (!_configured) {
        _configured = true;
        await AudioPlayer.global.setAudioContext(
          AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers)
              .build(),
        );
      }
      if (_players.length < 6) {
        _players.add(AudioPlayer()..setReleaseMode(ReleaseMode.stop));
      }
      final player = _players[_next++ % _players.length];
      onPlay?.call(Duration(milliseconds: (seconds * 1000).round()));
      await player.stop();
      await player.play(BytesSource(bytes, mimeType: 'audio/wav'));
    } on PlatformException {
      // No audio output: stay silent.
    } on MissingPluginException {
      // Tests.
    }
  }

  void dispose() {
    for (final p in _players) {
      p.dispose();
    }
  }
}
