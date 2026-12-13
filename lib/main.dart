import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'services/mic_service.dart';
import 'services/midi_service.dart';
import 'services/sound_service.dart';
import 'state/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await AppSettings.load();
  final midi = MidiService();
  final mic = MicService(settings: settings);
  final sound = SoundService(settings: settings, onPlay: mic.suppressFor);
  midi.addListener(() => mic.midiConnected = midi.isConnected);
  unawaited(midi.init());
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: midi),
        ChangeNotifierProvider.value(value: mic),
        Provider.value(value: sound),
      ],
      child: const PianoChordApp(),
    ),
  );
}
