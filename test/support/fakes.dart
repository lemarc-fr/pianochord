import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pianochord/app.dart';
import 'package:pianochord/platform/mic_source.dart';
import 'package:pianochord/platform/midi_source.dart';
import 'package:pianochord/services/mic_service.dart';
import 'package:pianochord/services/midi_service.dart';
import 'package:pianochord/services/sound_service.dart';
import 'package:pianochord/state/settings.dart';
import 'package:provider/provider.dart';

class FakeMicSource implements MicSource {
  FakeMicSource({this.sampleRate = 44100, this.deny = false});

  final int sampleRate;
  final bool deny;
  final _controller = StreamController<Float32List>.broadcast();
  bool running = false;

  @override
  Stream<Float32List> get samples => _controller.stream;

  @override
  Future<int> start() async {
    if (deny) throw const MicPermissionDenied();
    running = true;
    return sampleRate;
  }

  @override
  Future<void> stop() async => running = false;

  /// Sends audio in microphone-sized chunks.
  void feed(List<double> audio, {int chunk = 2048}) {
    for (var i = 0; i < audio.length; i += chunk) {
      final end = i + chunk < audio.length ? i + chunk : audio.length;
      _controller.add(Float32List.fromList(audio.sublist(i, end)));
    }
  }
}

class FakeMidiSource implements MidiSource {
  final _controller = StreamController<MidiEvent>.broadcast();
  List<MidiDeviceInfo> list = [];

  @override
  Future<bool> get available async => true;

  @override
  bool get supportsBluetoothScan => true;

  @override
  Stream<MidiEvent> get events => _controller.stream;

  @override
  Future<List<MidiDeviceInfo>> devices() async => list;

  @override
  Future<void> connect(String id) async {
    list = [
      for (final d in list)
        MidiDeviceInfo(
          id: d.id,
          name: d.name,
          transport: d.transport,
          connected: d.id == id,
        ),
    ];
  }

  @override
  Future<void> disconnect() async {
    list = [
      for (final d in list)
        MidiDeviceInfo(id: d.id, name: d.name, transport: d.transport),
    ];
  }

  @override
  Future<void> scanBluetooth() async {}

  void send(MidiEvent e) => _controller.add(e);
}

class TestApp {
  TestApp._(
    this.settings,
    this.mic,
    this.midi,
    this.micSource,
    this.midiSource,
  );

  final AppSettings settings;
  final MicService mic;
  final MidiService midi;
  final FakeMicSource micSource;
  final FakeMidiSource midiSource;

  static Future<TestApp> create({
    Locale locale = const Locale('en'),
    FakeMicSource? micSource,
  }) async {
    final settings = AppSettings()
      ..soundOn = false
      ..locale = locale;
    final mic = FakeMicSource();
    final micS = micSource ?? mic;
    final midiS = FakeMidiSource();
    final micService = MicService(settings: settings, source: micS);
    final midiService = MidiService(source: midiS);
    midiService.addListener(
      () => micService.midiConnected = midiService.isConnected,
    );
    await midiService.init();
    return TestApp._(settings, micService, midiService, micS, midiS);
  }

  Widget widget({Widget? home}) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider.value(value: midi),
      ChangeNotifierProvider.value(value: mic),
      Provider.value(value: SoundService(settings: settings)),
    ],
    child: PianoChordApp(home: home),
  );
}

/// Phone screen in logical pixels.
void setPhoneSize(WidgetTester tester, {Size size = const Size(411, 891)}) {
  tester.view.physicalSize = size * 2.625;
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

/// Real fonts instead of the test font, for screenshots.
Future<void> loadFonts() async {
  final nunito = FontLoader('Nunito');
  for (final w in ['Regular', 'SemiBold', 'Bold', 'ExtraBold']) {
    nunito.addFont(
      Future.value(
        ByteData.sublistView(
          File('assets/fonts/Nunito-$w.ttf').readAsBytesSync(),
        ),
      ),
    );
  }
  await nunito.load();
  final symbols = FontLoader('MusicSymbols')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('assets/fonts/MusicSymbols.ttf').readAsBytesSync(),
        ),
      ),
    );
  await symbols.load();
  // Chips.
  final roboto = FontLoader('Roboto')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('assets/fonts/Roboto-Regular.ttf').readAsBytesSync(),
        ),
      ),
    );
  await roboto.load();
  final flutterRoot =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable)
          .parent
          .parent
          .parent
          .parent
          .parent
          .parent
          .path;
  final icons = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
}
