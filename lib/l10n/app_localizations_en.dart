// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Piano Chords';

  @override
  String get homeTitle => 'Roll over, Beethoven!';

  @override
  String get homeSubtitle => 'Choose a module to start practicing.';

  @override
  String get instructions => 'Instructions';

  @override
  String get microphone => 'Microphone';

  @override
  String get moduleChords => 'Chords';

  @override
  String get moduleChordsDescription =>
      'Build fluency with chords across all roots and qualities.';

  @override
  String get moduleInversions => 'Inversions';

  @override
  String get moduleInversionsDescription =>
      'Practice chords in different positions across the keyboard.';

  @override
  String get moduleProgressions => 'Progressions';

  @override
  String get moduleProgressionsDescription =>
      'Play common chord progressions in every key.';

  @override
  String get moduleSlashChords => 'Slash Chords';

  @override
  String get moduleSlashChordsDescription =>
      'Play chords over a different bass note, like G/C.';

  @override
  String get moduleScales => 'Scales';

  @override
  String get moduleScalesDescription =>
      'Play major, minor, pentatonic, blues and modal scales note by note.';

  @override
  String get navHome => 'Home';

  @override
  String get navDevices => 'Devices';

  @override
  String get navKeyboard => 'Keyboard';

  @override
  String get navTheme => 'Theme';

  @override
  String get navLanguage => 'Language';

  @override
  String get themeSystem => 'System Theme';

  @override
  String get themeLight => 'Light Theme';

  @override
  String get themeDark => 'Dark Theme';

  @override
  String get languageSystem => 'System language';

  @override
  String get chooseTheme => 'Choose Theme';

  @override
  String get lessonSettings => 'Lesson Settings';

  @override
  String get root => 'Root';

  @override
  String get keys => 'Keys';

  @override
  String get all => 'All';

  @override
  String get accidentalNotation => 'Accidental notation';

  @override
  String get sharps => '# Sharps';

  @override
  String get flats => '♭ Flats';

  @override
  String get chordQualities => 'Chord Qualities';

  @override
  String get inversionsSection => 'Inversions';

  @override
  String get inversionRoot => 'Root position';

  @override
  String get inversionFirst => '1st inversion';

  @override
  String get inversionSecond => '2nd inversion';

  @override
  String get inversionThird => '3rd inversion';

  @override
  String get inversionThirdNote =>
      'The 3rd inversion only exists for seventh chords.';

  @override
  String get progressionsSection => 'Progressions';

  @override
  String get scalesSection => 'Scales';

  @override
  String get scaleMajor => 'Major';

  @override
  String get scaleNaturalMinor => 'Natural minor';

  @override
  String get scaleHarmonicMinor => 'Harmonic minor';

  @override
  String get scaleMelodicMinor => 'Melodic minor';

  @override
  String get scaleMajorPentatonic => 'Major pentatonic';

  @override
  String get scaleMinorPentatonic => 'Minor pentatonic';

  @override
  String get scaleBlues => 'Blues';

  @override
  String get scaleChromatic => 'Chromatic';

  @override
  String get scaleDorian => 'Dorian';

  @override
  String get scalePhrygian => 'Phrygian';

  @override
  String get scaleLydian => 'Lydian';

  @override
  String get scaleMixolydian => 'Mixolydian';

  @override
  String get scaleLocrian => 'Locrian';

  @override
  String get directionSection => 'Direction';

  @override
  String get directionUp => 'Ascending';

  @override
  String get directionDown => 'Descending';

  @override
  String get directionUpDown => 'Up and down';

  @override
  String get bassSection => 'Bass note';

  @override
  String get bassThird => 'Third (C/E)';

  @override
  String get bassFifth => 'Fifth (C/G)';

  @override
  String get bassSecond => '2nd (C/D)';

  @override
  String get bassFourth => '4th (C/F)';

  @override
  String get bassSixth => '6th (C/A)';

  @override
  String get bassFlatSeventh => '♭7 (C/B♭)';

  @override
  String get sevenths => 'Seventh chords';

  @override
  String get lessonOptions => 'Lesson Options';

  @override
  String get showHints => 'Show Hints';

  @override
  String get hintsNone => 'No Hints';

  @override
  String get hintsAll => 'Show All Hints';

  @override
  String get hintsRoot => 'Show Chord Root Hint Only';

  @override
  String get hintsOnWrong => 'Only on wrong';

  @override
  String get strictMode => 'Strict Mode (Match inversion exactly)';

  @override
  String get strictModeScales => 'Strict Mode (Stay in the same octave)';

  @override
  String get moveOnWrong => 'Move On Wrong';

  @override
  String get hintsBaseOctave => 'Show Hints Only on Base Octave';

  @override
  String get qualityMajor => 'Major';

  @override
  String get qualityMajor7 => 'Major Seventh';

  @override
  String get qualityMinor => 'Minor';

  @override
  String get qualityDiminished => 'Diminished';

  @override
  String get qualityAugmented => 'Augmented';

  @override
  String get qualitySuspended => 'Suspended';

  @override
  String get qualitySeventh => 'Seventh';

  @override
  String get qualityMinor7 => 'Minor Seventh';

  @override
  String get qualityHalfDiminished => 'Half-diminished';

  @override
  String get qualityDiminished7 => 'Diminished Seventh';

  @override
  String get playTheChord => 'Play the chord';

  @override
  String get playTheScale => 'Play the scale';

  @override
  String get inputListening => 'Listening to your piano…';

  @override
  String get inputMicStarting => 'Starting the microphone…';

  @override
  String get inputTapKeys => 'Tap the notes of the chord';

  @override
  String inputMidi(String device) {
    return 'Playing on $device';
  }

  @override
  String get inputMicOff => 'Microphone off: tap the notes of the chord';

  @override
  String get inputMicDenied =>
      'Microphone access refused: tap the notes of the chord';

  @override
  String get inputMicNotHere =>
      'The microphone cannot check inversions: tap the notes or use MIDI';

  @override
  String get inversionLabelRoot => 'root position';

  @override
  String get inversionLabel1 => '1st inversion';

  @override
  String get inversionLabel2 => '2nd inversion';

  @override
  String get inversionLabel3 => '3rd inversion';

  @override
  String inKey(String key) {
    return 'in $key';
  }

  @override
  String statsCorrect(int count) {
    return '$count correct';
  }

  @override
  String statsWrong(int count) {
    return '$count wrong';
  }

  @override
  String statsStreak(int count) {
    return 'streak $count';
  }

  @override
  String get skip => 'Skip';

  @override
  String get playChordTooltip => 'Hear the chord';

  @override
  String get soundOn => 'Sound on';

  @override
  String get soundOff => 'Sound off';

  @override
  String get pianoConfiguration => 'Piano Configuration';

  @override
  String get autoSetup => 'Auto Setup';

  @override
  String get selectRange => 'Select Piano Key Range:';

  @override
  String get selectMiddleC => 'Select middle C:';

  @override
  String middleCValue(String note, int number) {
    return '$note - MIDI Number: $number';
  }

  @override
  String get autoSetupLowest => 'Press the lowest key of your keyboard';

  @override
  String get autoSetupHighest => 'Now press the highest key';

  @override
  String get autoSetupNeedsMidi => 'Connect a MIDI keyboard to use Auto Setup.';

  @override
  String autoSetupDone(String range) {
    return 'Key range set to $range.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get micRecognition => 'Microphone recognition';

  @override
  String get enableMic => 'Enable microphone recognition';

  @override
  String get autoCalibrate => 'Auto-calibrate';

  @override
  String get inputLevel => 'Input level';

  @override
  String get advanced => 'Advanced';

  @override
  String get listening => 'Listening';

  @override
  String sensitivity(int value) {
    return 'Sensitivity: $value%';
  }

  @override
  String minChordScore(int value) {
    return 'Minimum chord score: $value / 100';
  }

  @override
  String get candidateChords => 'Candidate chords';

  @override
  String get uncertain => 'Uncertain — no clear chord match';

  @override
  String get waitingForSound => 'Waiting for sound…';

  @override
  String get recognizedChords => 'Recognized chords';

  @override
  String get clear => 'Clear';

  @override
  String get noRecognized => 'No chords have passed the minimum score yet.';

  @override
  String get micFooter =>
      'Place your device near your piano, start listening, and play a note or chord. Audio is analyzed on this device and never recorded or sent anywhere.';

  @override
  String get micPausedMidi =>
      'A MIDI device is connected: microphone recognition is paused.';

  @override
  String get micDenied =>
      'Microphone access was refused. Allow it in the system settings, then try again.';

  @override
  String get micUnavailable => 'No microphone is available.';

  @override
  String get micOff => 'Microphone recognition is off.';

  @override
  String get retry => 'Try again';

  @override
  String get calibrating => 'Auto-calibrate';

  @override
  String get calibrateQuiet => 'Stay quiet for 2 seconds…';

  @override
  String get calibratePlay => 'Now play and hold a chord…';

  @override
  String calibrateDone(String noise, String gate) {
    return 'Done: room noise $noise dBFS, sounds below $gate dBFS are ignored.';
  }

  @override
  String calibrateNoChord(String noise) {
    return 'Room noise measured ($noise dBFS). No chord was heard, so the sensitivity was not changed.';
  }

  @override
  String get calibrateFailed => 'The microphone could not be started.';

  @override
  String get devices => 'Devices';

  @override
  String get midiDevices => 'MIDI keyboards';

  @override
  String get noMidiDevice => 'No MIDI keyboard connected';

  @override
  String get noMidiDeviceHelp =>
      'Plug in a USB MIDI keyboard or search for a Bluetooth one.';

  @override
  String get noMidiDeviceHelpWeb =>
      'Plug in a USB MIDI keyboard, then tap Refresh. Bluetooth keyboards must first be paired with your device.';

  @override
  String get midiUnavailable => 'This device or browser does not support MIDI.';

  @override
  String get scanBluetooth => 'Search Bluetooth MIDI';

  @override
  String get scanning => 'Searching…';

  @override
  String get refresh => 'Refresh';

  @override
  String get scan => 'Scan';

  @override
  String get bluetoothScanHelp =>
      'Put your MIDI device in Bluetooth pairing mode, then tap Scan.';

  @override
  String get usbRefreshHelp => 'Plug in your MIDI device, then tap Refresh.';

  @override
  String get noMidiDevicesFound => 'No MIDI Devices Found';

  @override
  String get connectMidiDevice => 'Connect your MIDI device';

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get connected => 'Connected';

  @override
  String get transportUsb => 'USB';

  @override
  String get transportBluetooth => 'Bluetooth';

  @override
  String get transportOther => 'MIDI';

  @override
  String get errorBluetoothOff => 'Turn on Bluetooth first.';

  @override
  String get errorPermission => 'Permission refused.';

  @override
  String get errorConnect => 'Could not connect to this keyboard.';

  @override
  String get otherInputs => 'Other ways to play';

  @override
  String get onScreenAlways => 'The on-screen keyboard is always available.';

  @override
  String get micStatusOn => 'Microphone recognition on';

  @override
  String get micStatusOff => 'Microphone recognition off';

  @override
  String get howToPlay => 'How would you like to play?';

  @override
  String get tapOption => 'Tap an option to learn how to play.';

  @override
  String get usbMidi => 'USB MIDI';

  @override
  String get bluetoothMidi => 'Bluetooth MIDI';

  @override
  String get onScreenKeyboard => 'On-screen keyboard';

  @override
  String get more => 'More';

  @override
  String get setUpSteps => 'Set up in three steps';

  @override
  String get chooseLesson => 'Choose a lesson';

  @override
  String get usbTitle => 'Connect with a cable';

  @override
  String get usbBody =>
      'Plug your MIDI keyboard into your phone or tablet with a USB cable: every key you play is read exactly, inversions included.';

  @override
  String get usbStep1 =>
      'Connect the keyboard with a USB cable (use a USB-C or OTG adapter if needed).';

  @override
  String get usbStep2 =>
      'The keyboard connects by itself: check it in the Devices tab.';

  @override
  String get usbStep3 =>
      'In the Keyboard tab, use Auto Setup to match your key range.';

  @override
  String get usbNote =>
      'Some keyboards need their own power supply when connected to a phone. On the web, USB MIDI works in Chrome and Edge.';

  @override
  String get btTitle => 'Connect wirelessly';

  @override
  String get btBody =>
      'Use a keyboard with Bluetooth MIDI: every key you play is read exactly, inversions included.';

  @override
  String get btStep1 =>
      'Turn on Bluetooth MIDI on your keyboard and Bluetooth on your phone.';

  @override
  String get btStep2 =>
      'In the Devices tab, tap Search Bluetooth MIDI and allow nearby devices.';

  @override
  String get btStep3 => 'Tap your keyboard in the list to connect it.';

  @override
  String get btNote =>
      'Do not pair the keyboard in the phone\'s Bluetooth settings: connect it from the Devices tab. On the web, pair it with the system first.';

  @override
  String get micTitle => 'Play your real piano';

  @override
  String get micBody =>
      'Use your phone or tablet microphone to recognize chords played on your piano in the Chords module.';

  @override
  String get micStep1 =>
      'Open a Chords lesson without a MIDI device connected to start microphone recognition automatically. Tap the microphone icon to turn it off or adjust sensitivity and the minimum chord score.';

  @override
  String get micStep2 =>
      'Place your device near your piano, return to the lesson, and allow microphone access.';

  @override
  String get micStep3 =>
      'Hold each chord briefly. Release it before repeating the same chord so it counts as a new attempt.';

  @override
  String get micNote =>
      'Microphone recognition is available in Chords and Progressions and matches tones across octaves. It does not check inversions. Connecting a MIDI device pauses recognition and disables its settings.';

  @override
  String get screenTitle => 'Play on the screen';

  @override
  String get screenBody =>
      'No piano nearby? Tap the keys of the on-screen keyboard to build each chord.';

  @override
  String get screenStep1 => 'Open a lesson from the home screen.';

  @override
  String get screenStep2 =>
      'Tap each note of the chord: notes stay selected. Tap a note again to unselect it.';

  @override
  String get screenStep3 =>
      'The chord is checked as soon as it has enough notes.';

  @override
  String get screenNote =>
      'Tip: narrow the key range in the Keyboard tab to get bigger keys.';
}
