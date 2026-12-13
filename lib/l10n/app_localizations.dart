import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Piano Chords'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Roll over, Beethoven!'**
  String get homeTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a module to start practicing.'**
  String get homeSubtitle;

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructions;

  /// No description provided for @microphone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get microphone;

  /// No description provided for @moduleChords.
  ///
  /// In en, this message translates to:
  /// **'Chords'**
  String get moduleChords;

  /// No description provided for @moduleChordsDescription.
  ///
  /// In en, this message translates to:
  /// **'Build fluency with chords across all roots and qualities.'**
  String get moduleChordsDescription;

  /// No description provided for @moduleInversions.
  ///
  /// In en, this message translates to:
  /// **'Inversions'**
  String get moduleInversions;

  /// No description provided for @moduleInversionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Practice chords in different positions across the keyboard.'**
  String get moduleInversionsDescription;

  /// No description provided for @moduleProgressions.
  ///
  /// In en, this message translates to:
  /// **'Progressions'**
  String get moduleProgressions;

  /// No description provided for @moduleProgressionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Play common chord progressions in every key.'**
  String get moduleProgressionsDescription;

  /// No description provided for @moduleSlashChords.
  ///
  /// In en, this message translates to:
  /// **'Slash Chords'**
  String get moduleSlashChords;

  /// No description provided for @moduleSlashChordsDescription.
  ///
  /// In en, this message translates to:
  /// **'Play chords over a different bass note, like G/C.'**
  String get moduleSlashChordsDescription;

  /// No description provided for @moduleScales.
  ///
  /// In en, this message translates to:
  /// **'Scales'**
  String get moduleScales;

  /// No description provided for @moduleScalesDescription.
  ///
  /// In en, this message translates to:
  /// **'Play major, minor, pentatonic, blues and modal scales note by note.'**
  String get moduleScalesDescription;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get navDevices;

  /// No description provided for @navKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get navKeyboard;

  /// No description provided for @navTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get navTheme;

  /// No description provided for @navLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get navLanguage;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System Theme'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light Theme'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Theme'**
  String get themeDark;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get languageSystem;

  /// No description provided for @chooseTheme.
  ///
  /// In en, this message translates to:
  /// **'Choose Theme'**
  String get chooseTheme;

  /// No description provided for @lessonSettings.
  ///
  /// In en, this message translates to:
  /// **'Lesson Settings'**
  String get lessonSettings;

  /// No description provided for @root.
  ///
  /// In en, this message translates to:
  /// **'Root'**
  String get root;

  /// No description provided for @keys.
  ///
  /// In en, this message translates to:
  /// **'Keys'**
  String get keys;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @accidentalNotation.
  ///
  /// In en, this message translates to:
  /// **'Accidental notation'**
  String get accidentalNotation;

  /// No description provided for @sharps.
  ///
  /// In en, this message translates to:
  /// **'# Sharps'**
  String get sharps;

  /// No description provided for @flats.
  ///
  /// In en, this message translates to:
  /// **'♭ Flats'**
  String get flats;

  /// No description provided for @chordQualities.
  ///
  /// In en, this message translates to:
  /// **'Chord Qualities'**
  String get chordQualities;

  /// No description provided for @inversionsSection.
  ///
  /// In en, this message translates to:
  /// **'Inversions'**
  String get inversionsSection;

  /// No description provided for @inversionRoot.
  ///
  /// In en, this message translates to:
  /// **'Root position'**
  String get inversionRoot;

  /// No description provided for @inversionFirst.
  ///
  /// In en, this message translates to:
  /// **'1st inversion'**
  String get inversionFirst;

  /// No description provided for @inversionSecond.
  ///
  /// In en, this message translates to:
  /// **'2nd inversion'**
  String get inversionSecond;

  /// No description provided for @inversionThird.
  ///
  /// In en, this message translates to:
  /// **'3rd inversion'**
  String get inversionThird;

  /// No description provided for @inversionThirdNote.
  ///
  /// In en, this message translates to:
  /// **'The 3rd inversion only exists for seventh chords.'**
  String get inversionThirdNote;

  /// No description provided for @progressionsSection.
  ///
  /// In en, this message translates to:
  /// **'Progressions'**
  String get progressionsSection;

  /// No description provided for @scalesSection.
  ///
  /// In en, this message translates to:
  /// **'Scales'**
  String get scalesSection;

  /// No description provided for @scaleMajor.
  ///
  /// In en, this message translates to:
  /// **'Major'**
  String get scaleMajor;

  /// No description provided for @scaleNaturalMinor.
  ///
  /// In en, this message translates to:
  /// **'Natural minor'**
  String get scaleNaturalMinor;

  /// No description provided for @scaleHarmonicMinor.
  ///
  /// In en, this message translates to:
  /// **'Harmonic minor'**
  String get scaleHarmonicMinor;

  /// No description provided for @scaleMelodicMinor.
  ///
  /// In en, this message translates to:
  /// **'Melodic minor'**
  String get scaleMelodicMinor;

  /// No description provided for @scaleMajorPentatonic.
  ///
  /// In en, this message translates to:
  /// **'Major pentatonic'**
  String get scaleMajorPentatonic;

  /// No description provided for @scaleMinorPentatonic.
  ///
  /// In en, this message translates to:
  /// **'Minor pentatonic'**
  String get scaleMinorPentatonic;

  /// No description provided for @scaleBlues.
  ///
  /// In en, this message translates to:
  /// **'Blues'**
  String get scaleBlues;

  /// No description provided for @scaleChromatic.
  ///
  /// In en, this message translates to:
  /// **'Chromatic'**
  String get scaleChromatic;

  /// No description provided for @scaleDorian.
  ///
  /// In en, this message translates to:
  /// **'Dorian'**
  String get scaleDorian;

  /// No description provided for @scalePhrygian.
  ///
  /// In en, this message translates to:
  /// **'Phrygian'**
  String get scalePhrygian;

  /// No description provided for @scaleLydian.
  ///
  /// In en, this message translates to:
  /// **'Lydian'**
  String get scaleLydian;

  /// No description provided for @scaleMixolydian.
  ///
  /// In en, this message translates to:
  /// **'Mixolydian'**
  String get scaleMixolydian;

  /// No description provided for @scaleLocrian.
  ///
  /// In en, this message translates to:
  /// **'Locrian'**
  String get scaleLocrian;

  /// No description provided for @directionSection.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get directionSection;

  /// No description provided for @directionUp.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get directionUp;

  /// No description provided for @directionDown.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get directionDown;

  /// No description provided for @directionUpDown.
  ///
  /// In en, this message translates to:
  /// **'Up and down'**
  String get directionUpDown;

  /// No description provided for @bassSection.
  ///
  /// In en, this message translates to:
  /// **'Bass note'**
  String get bassSection;

  /// No description provided for @bassThird.
  ///
  /// In en, this message translates to:
  /// **'Third (C/E)'**
  String get bassThird;

  /// No description provided for @bassFifth.
  ///
  /// In en, this message translates to:
  /// **'Fifth (C/G)'**
  String get bassFifth;

  /// No description provided for @bassSecond.
  ///
  /// In en, this message translates to:
  /// **'2nd (C/D)'**
  String get bassSecond;

  /// No description provided for @bassFourth.
  ///
  /// In en, this message translates to:
  /// **'4th (C/F)'**
  String get bassFourth;

  /// No description provided for @bassSixth.
  ///
  /// In en, this message translates to:
  /// **'6th (C/A)'**
  String get bassSixth;

  /// No description provided for @bassFlatSeventh.
  ///
  /// In en, this message translates to:
  /// **'♭7 (C/B♭)'**
  String get bassFlatSeventh;

  /// No description provided for @sevenths.
  ///
  /// In en, this message translates to:
  /// **'Seventh chords'**
  String get sevenths;

  /// No description provided for @lessonOptions.
  ///
  /// In en, this message translates to:
  /// **'Lesson Options'**
  String get lessonOptions;

  /// No description provided for @showHints.
  ///
  /// In en, this message translates to:
  /// **'Show Hints'**
  String get showHints;

  /// No description provided for @hintsNone.
  ///
  /// In en, this message translates to:
  /// **'No Hints'**
  String get hintsNone;

  /// No description provided for @hintsAll.
  ///
  /// In en, this message translates to:
  /// **'Show All Hints'**
  String get hintsAll;

  /// No description provided for @hintsRoot.
  ///
  /// In en, this message translates to:
  /// **'Show Chord Root Hint Only'**
  String get hintsRoot;

  /// No description provided for @hintsOnWrong.
  ///
  /// In en, this message translates to:
  /// **'Only on wrong'**
  String get hintsOnWrong;

  /// No description provided for @strictMode.
  ///
  /// In en, this message translates to:
  /// **'Strict Mode (Match inversion exactly)'**
  String get strictMode;

  /// No description provided for @strictModeScales.
  ///
  /// In en, this message translates to:
  /// **'Strict Mode (Stay in the same octave)'**
  String get strictModeScales;

  /// No description provided for @moveOnWrong.
  ///
  /// In en, this message translates to:
  /// **'Move On Wrong'**
  String get moveOnWrong;

  /// No description provided for @hintsBaseOctave.
  ///
  /// In en, this message translates to:
  /// **'Show Hints Only on Base Octave'**
  String get hintsBaseOctave;

  /// No description provided for @qualityMajor.
  ///
  /// In en, this message translates to:
  /// **'Major'**
  String get qualityMajor;

  /// No description provided for @qualityMajor7.
  ///
  /// In en, this message translates to:
  /// **'Major Seventh'**
  String get qualityMajor7;

  /// No description provided for @qualityMinor.
  ///
  /// In en, this message translates to:
  /// **'Minor'**
  String get qualityMinor;

  /// No description provided for @qualityDiminished.
  ///
  /// In en, this message translates to:
  /// **'Diminished'**
  String get qualityDiminished;

  /// No description provided for @qualityAugmented.
  ///
  /// In en, this message translates to:
  /// **'Augmented'**
  String get qualityAugmented;

  /// No description provided for @qualitySuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get qualitySuspended;

  /// No description provided for @qualitySeventh.
  ///
  /// In en, this message translates to:
  /// **'Seventh'**
  String get qualitySeventh;

  /// No description provided for @qualityMinor7.
  ///
  /// In en, this message translates to:
  /// **'Minor Seventh'**
  String get qualityMinor7;

  /// No description provided for @qualityHalfDiminished.
  ///
  /// In en, this message translates to:
  /// **'Half-diminished'**
  String get qualityHalfDiminished;

  /// No description provided for @qualityDiminished7.
  ///
  /// In en, this message translates to:
  /// **'Diminished Seventh'**
  String get qualityDiminished7;

  /// No description provided for @playTheChord.
  ///
  /// In en, this message translates to:
  /// **'Play the chord'**
  String get playTheChord;

  /// No description provided for @playTheScale.
  ///
  /// In en, this message translates to:
  /// **'Play the scale'**
  String get playTheScale;

  /// No description provided for @inputListening.
  ///
  /// In en, this message translates to:
  /// **'Listening to your piano…'**
  String get inputListening;

  /// No description provided for @inputMicStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting the microphone…'**
  String get inputMicStarting;

  /// No description provided for @inputTapKeys.
  ///
  /// In en, this message translates to:
  /// **'Tap the notes of the chord'**
  String get inputTapKeys;

  /// No description provided for @inputMidi.
  ///
  /// In en, this message translates to:
  /// **'Playing on {device}'**
  String inputMidi(String device);

  /// No description provided for @inputMicOff.
  ///
  /// In en, this message translates to:
  /// **'Microphone off: tap the notes of the chord'**
  String get inputMicOff;

  /// No description provided for @inputMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone access refused: tap the notes of the chord'**
  String get inputMicDenied;

  /// No description provided for @inputMicNotHere.
  ///
  /// In en, this message translates to:
  /// **'The microphone cannot check inversions: tap the notes or use MIDI'**
  String get inputMicNotHere;

  /// No description provided for @inversionLabelRoot.
  ///
  /// In en, this message translates to:
  /// **'root position'**
  String get inversionLabelRoot;

  /// No description provided for @inversionLabel1.
  ///
  /// In en, this message translates to:
  /// **'1st inversion'**
  String get inversionLabel1;

  /// No description provided for @inversionLabel2.
  ///
  /// In en, this message translates to:
  /// **'2nd inversion'**
  String get inversionLabel2;

  /// No description provided for @inversionLabel3.
  ///
  /// In en, this message translates to:
  /// **'3rd inversion'**
  String get inversionLabel3;

  /// No description provided for @inKey.
  ///
  /// In en, this message translates to:
  /// **'in {key}'**
  String inKey(String key);

  /// No description provided for @statsCorrect.
  ///
  /// In en, this message translates to:
  /// **'{count} correct'**
  String statsCorrect(int count);

  /// No description provided for @statsWrong.
  ///
  /// In en, this message translates to:
  /// **'{count} wrong'**
  String statsWrong(int count);

  /// No description provided for @statsStreak.
  ///
  /// In en, this message translates to:
  /// **'streak {count}'**
  String statsStreak(int count);

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @playChordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hear the chord'**
  String get playChordTooltip;

  /// No description provided for @soundOn.
  ///
  /// In en, this message translates to:
  /// **'Sound on'**
  String get soundOn;

  /// No description provided for @soundOff.
  ///
  /// In en, this message translates to:
  /// **'Sound off'**
  String get soundOff;

  /// No description provided for @pianoConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Piano Configuration'**
  String get pianoConfiguration;

  /// No description provided for @autoSetup.
  ///
  /// In en, this message translates to:
  /// **'Auto Setup'**
  String get autoSetup;

  /// No description provided for @selectRange.
  ///
  /// In en, this message translates to:
  /// **'Select Piano Key Range:'**
  String get selectRange;

  /// No description provided for @selectMiddleC.
  ///
  /// In en, this message translates to:
  /// **'Select middle C:'**
  String get selectMiddleC;

  /// No description provided for @middleCValue.
  ///
  /// In en, this message translates to:
  /// **'{note} - MIDI Number: {number}'**
  String middleCValue(String note, int number);

  /// No description provided for @autoSetupLowest.
  ///
  /// In en, this message translates to:
  /// **'Press the lowest key of your keyboard'**
  String get autoSetupLowest;

  /// No description provided for @autoSetupHighest.
  ///
  /// In en, this message translates to:
  /// **'Now press the highest key'**
  String get autoSetupHighest;

  /// No description provided for @autoSetupNeedsMidi.
  ///
  /// In en, this message translates to:
  /// **'Connect a MIDI keyboard to use Auto Setup.'**
  String get autoSetupNeedsMidi;

  /// No description provided for @autoSetupDone.
  ///
  /// In en, this message translates to:
  /// **'Key range set to {range}.'**
  String autoSetupDone(String range);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @micRecognition.
  ///
  /// In en, this message translates to:
  /// **'Microphone recognition'**
  String get micRecognition;

  /// No description provided for @enableMic.
  ///
  /// In en, this message translates to:
  /// **'Enable microphone recognition'**
  String get enableMic;

  /// No description provided for @autoCalibrate.
  ///
  /// In en, this message translates to:
  /// **'Auto-calibrate'**
  String get autoCalibrate;

  /// No description provided for @inputLevel.
  ///
  /// In en, this message translates to:
  /// **'Input level'**
  String get inputLevel;

  /// No description provided for @advanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get listening;

  /// No description provided for @sensitivity.
  ///
  /// In en, this message translates to:
  /// **'Sensitivity: {value}%'**
  String sensitivity(int value);

  /// No description provided for @minChordScore.
  ///
  /// In en, this message translates to:
  /// **'Minimum chord score: {value} / 100'**
  String minChordScore(int value);

  /// No description provided for @candidateChords.
  ///
  /// In en, this message translates to:
  /// **'Candidate chords'**
  String get candidateChords;

  /// No description provided for @uncertain.
  ///
  /// In en, this message translates to:
  /// **'Uncertain — no clear chord match'**
  String get uncertain;

  /// No description provided for @waitingForSound.
  ///
  /// In en, this message translates to:
  /// **'Waiting for sound…'**
  String get waitingForSound;

  /// No description provided for @recognizedChords.
  ///
  /// In en, this message translates to:
  /// **'Recognized chords'**
  String get recognizedChords;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @noRecognized.
  ///
  /// In en, this message translates to:
  /// **'No chords have passed the minimum score yet.'**
  String get noRecognized;

  /// No description provided for @micFooter.
  ///
  /// In en, this message translates to:
  /// **'Place your device near your piano, start listening, and play a note or chord. Audio is analyzed on this device and never recorded or sent anywhere.'**
  String get micFooter;

  /// No description provided for @micPausedMidi.
  ///
  /// In en, this message translates to:
  /// **'A MIDI device is connected: microphone recognition is paused.'**
  String get micPausedMidi;

  /// No description provided for @micDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone access was refused. Allow it in the system settings, then try again.'**
  String get micDenied;

  /// No description provided for @micUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No microphone is available.'**
  String get micUnavailable;

  /// No description provided for @micOff.
  ///
  /// In en, this message translates to:
  /// **'Microphone recognition is off.'**
  String get micOff;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @calibrating.
  ///
  /// In en, this message translates to:
  /// **'Auto-calibrate'**
  String get calibrating;

  /// No description provided for @calibrateQuiet.
  ///
  /// In en, this message translates to:
  /// **'Stay quiet for 2 seconds…'**
  String get calibrateQuiet;

  /// No description provided for @calibratePlay.
  ///
  /// In en, this message translates to:
  /// **'Now play and hold a chord…'**
  String get calibratePlay;

  /// No description provided for @calibrateDone.
  ///
  /// In en, this message translates to:
  /// **'Done: room noise {noise} dBFS, sounds below {gate} dBFS are ignored.'**
  String calibrateDone(String noise, String gate);

  /// No description provided for @calibrateNoChord.
  ///
  /// In en, this message translates to:
  /// **'Room noise measured ({noise} dBFS). No chord was heard, so the sensitivity was not changed.'**
  String calibrateNoChord(String noise);

  /// No description provided for @calibrateFailed.
  ///
  /// In en, this message translates to:
  /// **'The microphone could not be started.'**
  String get calibrateFailed;

  /// No description provided for @devices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devices;

  /// No description provided for @midiDevices.
  ///
  /// In en, this message translates to:
  /// **'MIDI keyboards'**
  String get midiDevices;

  /// No description provided for @noMidiDevice.
  ///
  /// In en, this message translates to:
  /// **'No MIDI keyboard connected'**
  String get noMidiDevice;

  /// No description provided for @noMidiDeviceHelp.
  ///
  /// In en, this message translates to:
  /// **'Plug in a USB MIDI keyboard or search for a Bluetooth one.'**
  String get noMidiDeviceHelp;

  /// No description provided for @noMidiDeviceHelpWeb.
  ///
  /// In en, this message translates to:
  /// **'Plug in a USB MIDI keyboard, then tap Refresh. Bluetooth keyboards must first be paired with your device.'**
  String get noMidiDeviceHelpWeb;

  /// No description provided for @midiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This device or browser does not support MIDI.'**
  String get midiUnavailable;

  /// No description provided for @scanBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Search Bluetooth MIDI'**
  String get scanBluetooth;

  /// No description provided for @scanning.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get scanning;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// No description provided for @bluetoothScanHelp.
  ///
  /// In en, this message translates to:
  /// **'Put your MIDI device in Bluetooth pairing mode, then tap Scan.'**
  String get bluetoothScanHelp;

  /// No description provided for @usbRefreshHelp.
  ///
  /// In en, this message translates to:
  /// **'Plug in your MIDI device, then tap Refresh.'**
  String get usbRefreshHelp;

  /// No description provided for @noMidiDevicesFound.
  ///
  /// In en, this message translates to:
  /// **'No MIDI Devices Found'**
  String get noMidiDevicesFound;

  /// No description provided for @connectMidiDevice.
  ///
  /// In en, this message translates to:
  /// **'Connect your MIDI device'**
  String get connectMidiDevice;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @transportUsb.
  ///
  /// In en, this message translates to:
  /// **'USB'**
  String get transportUsb;

  /// No description provided for @transportBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get transportBluetooth;

  /// No description provided for @transportOther.
  ///
  /// In en, this message translates to:
  /// **'MIDI'**
  String get transportOther;

  /// No description provided for @errorBluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on Bluetooth first.'**
  String get errorBluetoothOff;

  /// No description provided for @errorPermission.
  ///
  /// In en, this message translates to:
  /// **'Permission refused.'**
  String get errorPermission;

  /// No description provided for @errorConnect.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to this keyboard.'**
  String get errorConnect;

  /// No description provided for @otherInputs.
  ///
  /// In en, this message translates to:
  /// **'Other ways to play'**
  String get otherInputs;

  /// No description provided for @onScreenAlways.
  ///
  /// In en, this message translates to:
  /// **'The on-screen keyboard is always available.'**
  String get onScreenAlways;

  /// No description provided for @micStatusOn.
  ///
  /// In en, this message translates to:
  /// **'Microphone recognition on'**
  String get micStatusOn;

  /// No description provided for @micStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Microphone recognition off'**
  String get micStatusOff;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How would you like to play?'**
  String get howToPlay;

  /// No description provided for @tapOption.
  ///
  /// In en, this message translates to:
  /// **'Tap an option to learn how to play.'**
  String get tapOption;

  /// No description provided for @usbMidi.
  ///
  /// In en, this message translates to:
  /// **'USB MIDI'**
  String get usbMidi;

  /// No description provided for @bluetoothMidi.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth MIDI'**
  String get bluetoothMidi;

  /// No description provided for @onScreenKeyboard.
  ///
  /// In en, this message translates to:
  /// **'On-screen keyboard'**
  String get onScreenKeyboard;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @setUpSteps.
  ///
  /// In en, this message translates to:
  /// **'Set up in three steps'**
  String get setUpSteps;

  /// No description provided for @chooseLesson.
  ///
  /// In en, this message translates to:
  /// **'Choose a lesson'**
  String get chooseLesson;

  /// No description provided for @usbTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect with a cable'**
  String get usbTitle;

  /// No description provided for @usbBody.
  ///
  /// In en, this message translates to:
  /// **'Plug your MIDI keyboard into your phone or tablet with a USB cable: every key you play is read exactly, inversions included.'**
  String get usbBody;

  /// No description provided for @usbStep1.
  ///
  /// In en, this message translates to:
  /// **'Connect the keyboard with a USB cable (use a USB-C or OTG adapter if needed).'**
  String get usbStep1;

  /// No description provided for @usbStep2.
  ///
  /// In en, this message translates to:
  /// **'The keyboard connects by itself: check it in the Devices tab.'**
  String get usbStep2;

  /// No description provided for @usbStep3.
  ///
  /// In en, this message translates to:
  /// **'In the Keyboard tab, use Auto Setup to match your key range.'**
  String get usbStep3;

  /// No description provided for @usbNote.
  ///
  /// In en, this message translates to:
  /// **'Some keyboards need their own power supply when connected to a phone. On the web, USB MIDI works in Chrome and Edge.'**
  String get usbNote;

  /// No description provided for @btTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect wirelessly'**
  String get btTitle;

  /// No description provided for @btBody.
  ///
  /// In en, this message translates to:
  /// **'Use a keyboard with Bluetooth MIDI: every key you play is read exactly, inversions included.'**
  String get btBody;

  /// No description provided for @btStep1.
  ///
  /// In en, this message translates to:
  /// **'Turn on Bluetooth MIDI on your keyboard and Bluetooth on your phone.'**
  String get btStep1;

  /// No description provided for @btStep2.
  ///
  /// In en, this message translates to:
  /// **'In the Devices tab, tap Search Bluetooth MIDI and allow nearby devices.'**
  String get btStep2;

  /// No description provided for @btStep3.
  ///
  /// In en, this message translates to:
  /// **'Tap your keyboard in the list to connect it.'**
  String get btStep3;

  /// No description provided for @btNote.
  ///
  /// In en, this message translates to:
  /// **'Do not pair the keyboard in the phone\'s Bluetooth settings: connect it from the Devices tab. On the web, pair it with the system first.'**
  String get btNote;

  /// No description provided for @micTitle.
  ///
  /// In en, this message translates to:
  /// **'Play your real piano'**
  String get micTitle;

  /// No description provided for @micBody.
  ///
  /// In en, this message translates to:
  /// **'Use your phone or tablet microphone to recognize chords played on your piano in the Chords module.'**
  String get micBody;

  /// No description provided for @micStep1.
  ///
  /// In en, this message translates to:
  /// **'Open a Chords lesson without a MIDI device connected to start microphone recognition automatically. Tap the microphone icon to turn it off or adjust sensitivity and the minimum chord score.'**
  String get micStep1;

  /// No description provided for @micStep2.
  ///
  /// In en, this message translates to:
  /// **'Place your device near your piano, return to the lesson, and allow microphone access.'**
  String get micStep2;

  /// No description provided for @micStep3.
  ///
  /// In en, this message translates to:
  /// **'Hold each chord briefly. Release it before repeating the same chord so it counts as a new attempt.'**
  String get micStep3;

  /// No description provided for @micNote.
  ///
  /// In en, this message translates to:
  /// **'Microphone recognition is available in Chords and Progressions and matches tones across octaves. It does not check inversions. Connecting a MIDI device pauses recognition and disables its settings.'**
  String get micNote;

  /// No description provided for @screenTitle.
  ///
  /// In en, this message translates to:
  /// **'Play on the screen'**
  String get screenTitle;

  /// No description provided for @screenBody.
  ///
  /// In en, this message translates to:
  /// **'No piano nearby? Tap the keys of the on-screen keyboard to build each chord.'**
  String get screenBody;

  /// No description provided for @screenStep1.
  ///
  /// In en, this message translates to:
  /// **'Open a lesson from the home screen.'**
  String get screenStep1;

  /// No description provided for @screenStep2.
  ///
  /// In en, this message translates to:
  /// **'Tap each note of the chord: notes stay selected. Tap a note again to unselect it.'**
  String get screenStep2;

  /// No description provided for @screenStep3.
  ///
  /// In en, this message translates to:
  /// **'The chord is checked as soon as it has enough notes.'**
  String get screenStep3;

  /// No description provided for @screenNote.
  ///
  /// In en, this message translates to:
  /// **'Tip: narrow the key range in the Keyboard tab to get bigger keys.'**
  String get screenNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
