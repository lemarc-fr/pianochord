// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Piano Chords';

  @override
  String get homeTitle => 'Pousse-toi, Beethoven !';

  @override
  String get homeSubtitle => 'Choisis un module pour t\'entraîner.';

  @override
  String get instructions => 'Instructions';

  @override
  String get microphone => 'Micro';

  @override
  String get moduleChords => 'Accords';

  @override
  String get moduleChordsDescription =>
      'Maîtrise les accords sur toutes les fondamentales et tous les types.';

  @override
  String get moduleInversions => 'Renversements';

  @override
  String get moduleInversionsDescription =>
      'Travaille les accords dans leurs différentes positions sur le clavier.';

  @override
  String get moduleProgressions => 'Enchaînements';

  @override
  String get moduleProgressionsDescription =>
      'Joue les enchaînements d\'accords courants dans toutes les tonalités.';

  @override
  String get moduleSlashChords => 'Accords slash';

  @override
  String get moduleSlashChordsDescription =>
      'Joue des accords sur une autre note de basse, comme G/C.';

  @override
  String get moduleScales => 'Gammes';

  @override
  String get moduleScalesDescription =>
      'Joue les gammes majeures, mineures, pentatoniques, blues et modales, note par note.';

  @override
  String get navHome => 'Accueil';

  @override
  String get navDevices => 'Appareils';

  @override
  String get navKeyboard => 'Clavier';

  @override
  String get navTheme => 'Thème';

  @override
  String get navLanguage => 'Langue';

  @override
  String get themeSystem => 'Thème du système';

  @override
  String get themeLight => 'Thème clair';

  @override
  String get themeDark => 'Thème sombre';

  @override
  String get languageSystem => 'Langue du système';

  @override
  String get chooseTheme => 'Choisir le thème';

  @override
  String get lessonSettings => 'Réglages de la leçon';

  @override
  String get root => 'Fondamentale';

  @override
  String get keys => 'Tonalités';

  @override
  String get all => 'Tout';

  @override
  String get accidentalNotation => 'Altérations';

  @override
  String get sharps => '# Dièses';

  @override
  String get flats => '♭ Bémols';

  @override
  String get chordQualities => 'Types d\'accords';

  @override
  String get inversionsSection => 'Renversements';

  @override
  String get inversionRoot => 'État fondamental';

  @override
  String get inversionFirst => '1er renversement';

  @override
  String get inversionSecond => '2e renversement';

  @override
  String get inversionThird => '3e renversement';

  @override
  String get inversionThirdNote =>
      'Le 3e renversement n\'existe que pour les accords de septième.';

  @override
  String get progressionsSection => 'Enchaînements';

  @override
  String get scalesSection => 'Gammes';

  @override
  String get scaleMajor => 'Majeure';

  @override
  String get scaleNaturalMinor => 'Mineure naturelle';

  @override
  String get scaleHarmonicMinor => 'Mineure harmonique';

  @override
  String get scaleMelodicMinor => 'Mineure mélodique';

  @override
  String get scaleMajorPentatonic => 'Pentatonique majeure';

  @override
  String get scaleMinorPentatonic => 'Pentatonique mineure';

  @override
  String get scaleBlues => 'Blues';

  @override
  String get scaleChromatic => 'Chromatique';

  @override
  String get scaleDorian => 'Dorien';

  @override
  String get scalePhrygian => 'Phrygien';

  @override
  String get scaleLydian => 'Lydien';

  @override
  String get scaleMixolydian => 'Mixolydien';

  @override
  String get scaleLocrian => 'Locrien';

  @override
  String get directionSection => 'Sens';

  @override
  String get directionUp => 'Montante';

  @override
  String get directionDown => 'Descendante';

  @override
  String get directionUpDown => 'Montante et descendante';

  @override
  String get bassSection => 'Note de basse';

  @override
  String get bassThird => 'Tierce (C/E)';

  @override
  String get bassFifth => 'Quinte (C/G)';

  @override
  String get bassSecond => 'Seconde (C/D)';

  @override
  String get bassFourth => 'Quarte (C/F)';

  @override
  String get bassSixth => 'Sixte (C/A)';

  @override
  String get bassFlatSeventh => 'Septième ♭ (C/B♭)';

  @override
  String get sevenths => 'Accords de septième';

  @override
  String get lessonOptions => 'Options de la leçon';

  @override
  String get showHints => 'Afficher les aides';

  @override
  String get hintsNone => 'Aucune aide';

  @override
  String get hintsAll => 'Toutes les aides';

  @override
  String get hintsRoot => 'Fondamentale seulement';

  @override
  String get hintsOnWrong => 'Seulement après une erreur';

  @override
  String get strictMode => 'Mode strict (renversement exact)';

  @override
  String get strictModeScales => 'Mode strict (rester dans la même octave)';

  @override
  String get moveOnWrong => 'Passer au suivant après une erreur';

  @override
  String get hintsBaseOctave => 'Aides seulement sur l\'octave de base';

  @override
  String get qualityMajor => 'Majeur';

  @override
  String get qualityMajor7 => 'Septième majeure';

  @override
  String get qualityMinor => 'Mineur';

  @override
  String get qualityDiminished => 'Diminué';

  @override
  String get qualityAugmented => 'Augmenté';

  @override
  String get qualitySuspended => 'Suspendu';

  @override
  String get qualitySeventh => 'Septième';

  @override
  String get qualityMinor7 => 'Mineur septième';

  @override
  String get qualityHalfDiminished => 'Demi-diminué';

  @override
  String get qualityDiminished7 => 'Septième diminuée';

  @override
  String get playTheChord => 'Joue l\'accord';

  @override
  String get playTheScale => 'Joue la gamme';

  @override
  String get inputListening => 'J\'écoute ton piano…';

  @override
  String get inputMicStarting => 'Démarrage du micro…';

  @override
  String get inputTapKeys => 'Touche les notes de l\'accord';

  @override
  String inputMidi(String device) {
    return 'Clavier : $device';
  }

  @override
  String get inputMicOff => 'Micro coupé : touche les notes de l\'accord';

  @override
  String get inputMicDenied =>
      'Accès au micro refusé : touche les notes de l\'accord';

  @override
  String get inputMicNotHere =>
      'Le micro ne vérifie pas les renversements : touche les notes ou utilise un clavier MIDI';

  @override
  String get inversionLabelRoot => 'état fondamental';

  @override
  String get inversionLabel1 => '1er renversement';

  @override
  String get inversionLabel2 => '2e renversement';

  @override
  String get inversionLabel3 => '3e renversement';

  @override
  String inKey(String key) {
    return 'en $key';
  }

  @override
  String statsCorrect(int count) {
    return '$count juste(s)';
  }

  @override
  String statsWrong(int count) {
    return '$count faux';
  }

  @override
  String statsStreak(int count) {
    return 'série $count';
  }

  @override
  String get skip => 'Passer';

  @override
  String get playChordTooltip => 'Écouter l\'accord';

  @override
  String get soundOn => 'Son activé';

  @override
  String get soundOff => 'Son coupé';

  @override
  String get pianoConfiguration => 'Configuration du piano';

  @override
  String get autoSetup => 'Réglage auto';

  @override
  String get selectRange => 'Étendue du clavier :';

  @override
  String get selectMiddleC => 'Do central :';

  @override
  String middleCValue(String note, int number) {
    return '$note - numéro MIDI : $number';
  }

  @override
  String get autoSetupLowest =>
      'Appuie sur la touche la plus grave de ton clavier';

  @override
  String get autoSetupHighest => 'Puis sur la touche la plus aiguë';

  @override
  String get autoSetupNeedsMidi =>
      'Connecte un clavier MIDI pour le réglage auto.';

  @override
  String autoSetupDone(String range) {
    return 'Étendue réglée sur $range.';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String get micRecognition => 'Reconnaissance par le micro';

  @override
  String get enableMic => 'Activer la reconnaissance par le micro';

  @override
  String get autoCalibrate => 'Calibrage auto';

  @override
  String get inputLevel => 'Niveau d\'entrée';

  @override
  String get advanced => 'Avancé';

  @override
  String get listening => 'Écoute';

  @override
  String sensitivity(int value) {
    return 'Sensibilité : $value %';
  }

  @override
  String minChordScore(int value) {
    return 'Score minimum d\'un accord : $value / 100';
  }

  @override
  String get candidateChords => 'Accords candidats';

  @override
  String get uncertain => 'Incertain — aucun accord clair';

  @override
  String get waitingForSound => 'En attente de son…';

  @override
  String get recognizedChords => 'Accords reconnus';

  @override
  String get clear => 'Effacer';

  @override
  String get noRecognized =>
      'Aucun accord n\'a encore atteint le score minimum.';

  @override
  String get micFooter =>
      'Pose ton appareil près du piano et joue une note ou un accord. Le son est analysé sur cet appareil, jamais enregistré ni envoyé.';

  @override
  String get micPausedMidi =>
      'Un clavier MIDI est connecté : la reconnaissance par le micro est en pause.';

  @override
  String get micDenied =>
      'L\'accès au micro a été refusé. Autorise-le dans les réglages du système, puis réessaie.';

  @override
  String get micUnavailable => 'Aucun micro n\'est disponible.';

  @override
  String get micOff => 'La reconnaissance par le micro est désactivée.';

  @override
  String get retry => 'Réessayer';

  @override
  String get calibrating => 'Calibrage auto';

  @override
  String get calibrateQuiet => 'Silence pendant 2 secondes…';

  @override
  String get calibratePlay => 'Maintenant, joue et tiens un accord…';

  @override
  String calibrateDone(String noise, String gate) {
    return 'Terminé : bruit ambiant $noise dBFS, les sons sous $gate dBFS sont ignorés.';
  }

  @override
  String calibrateNoChord(String noise) {
    return 'Bruit ambiant mesuré ($noise dBFS). Aucun accord entendu : la sensibilité n\'a pas changé.';
  }

  @override
  String get calibrateFailed => 'Le micro n\'a pas pu démarrer.';

  @override
  String get devices => 'Appareils';

  @override
  String get midiDevices => 'Claviers MIDI';

  @override
  String get noMidiDevice => 'Aucun clavier MIDI connecté';

  @override
  String get noMidiDeviceHelp =>
      'Branche un clavier MIDI USB ou recherche un clavier Bluetooth.';

  @override
  String get noMidiDeviceHelpWeb =>
      'Branche un clavier MIDI USB puis touche Actualiser. Les claviers Bluetooth doivent d\'abord être appairés avec ton appareil.';

  @override
  String get midiUnavailable =>
      'Cet appareil ou ce navigateur ne gère pas le MIDI.';

  @override
  String get scanBluetooth => 'Rechercher en Bluetooth';

  @override
  String get scanning => 'Recherche…';

  @override
  String get refresh => 'Actualiser';

  @override
  String get scan => 'Rechercher';

  @override
  String get bluetoothScanHelp =>
      'Mets ton appareil MIDI en mode d\'appairage Bluetooth, puis touche Rechercher.';

  @override
  String get usbRefreshHelp =>
      'Branche ton appareil MIDI, puis touche Actualiser.';

  @override
  String get noMidiDevicesFound => 'Aucun appareil MIDI trouvé';

  @override
  String get connectMidiDevice => 'Connecte ton appareil MIDI';

  @override
  String get connect => 'Connecter';

  @override
  String get disconnect => 'Déconnecter';

  @override
  String get connected => 'Connecté';

  @override
  String get transportUsb => 'USB';

  @override
  String get transportBluetooth => 'Bluetooth';

  @override
  String get transportOther => 'MIDI';

  @override
  String get errorBluetoothOff => 'Active d\'abord le Bluetooth.';

  @override
  String get errorPermission => 'Autorisation refusée.';

  @override
  String get errorConnect => 'Impossible de se connecter à ce clavier.';

  @override
  String get otherInputs => 'Autres façons de jouer';

  @override
  String get onScreenAlways => 'Le clavier à l\'écran est toujours disponible.';

  @override
  String get micStatusOn => 'Reconnaissance par le micro activée';

  @override
  String get micStatusOff => 'Reconnaissance par le micro désactivée';

  @override
  String get howToPlay => 'Comment veux-tu jouer ?';

  @override
  String get tapOption => 'Touche une option pour savoir comment faire.';

  @override
  String get usbMidi => 'MIDI USB';

  @override
  String get bluetoothMidi => 'MIDI Bluetooth';

  @override
  String get onScreenKeyboard => 'Clavier à l\'écran';

  @override
  String get more => 'Plus';

  @override
  String get setUpSteps => 'En trois étapes';

  @override
  String get chooseLesson => 'Choisir une leçon';

  @override
  String get usbTitle => 'Branche un câble';

  @override
  String get usbBody =>
      'Branche ton clavier MIDI sur ton téléphone ou ta tablette avec un câble USB : chaque touche est lue exactement, renversements compris.';

  @override
  String get usbStep1 =>
      'Branche le clavier avec un câble USB (avec un adaptateur USB-C ou OTG si besoin).';

  @override
  String get usbStep2 =>
      'Le clavier se connecte tout seul : vérifie-le dans l\'onglet Appareils.';

  @override
  String get usbStep3 =>
      'Dans l\'onglet Clavier, utilise le réglage auto pour adapter l\'étendue.';

  @override
  String get usbNote =>
      'Certains claviers ont besoin de leur propre alimentation avec un téléphone. Sur le web, le MIDI USB fonctionne dans Chrome et Edge.';

  @override
  String get btTitle => 'Sans fil';

  @override
  String get btBody =>
      'Utilise un clavier MIDI Bluetooth : chaque touche est lue exactement, renversements compris.';

  @override
  String get btStep1 =>
      'Active le MIDI Bluetooth du clavier et le Bluetooth du téléphone.';

  @override
  String get btStep2 =>
      'Dans l\'onglet Appareils, touche Rechercher en Bluetooth et autorise les appareils à proximité.';

  @override
  String get btStep3 => 'Touche ton clavier dans la liste pour le connecter.';

  @override
  String get btNote =>
      'N\'appaire pas le clavier dans les réglages Bluetooth du téléphone : connecte-le depuis l\'onglet Appareils. Sur le web, appaire-le d\'abord avec le système.';

  @override
  String get micTitle => 'Joue sur ton vrai piano';

  @override
  String get micBody =>
      'Utilise le micro de ton téléphone ou de ta tablette pour reconnaître les accords joués sur ton piano dans le module Accords.';

  @override
  String get micStep1 =>
      'Ouvre une leçon Accords sans clavier MIDI connecté : la reconnaissance démarre toute seule. Touche l\'icône du micro pour la couper ou régler la sensibilité et le score minimum.';

  @override
  String get micStep2 =>
      'Pose ton appareil près du piano, reviens à la leçon et autorise l\'accès au micro.';

  @override
  String get micStep3 =>
      'Tiens chaque accord un instant. Relâche-le avant de rejouer le même accord pour qu\'il compte comme un nouvel essai.';

  @override
  String get micNote =>
      'La reconnaissance par le micro fonctionne dans Accords et Enchaînements et reconnaît les notes quelle que soit l\'octave. Elle ne vérifie pas les renversements. Connecter un clavier MIDI la met en pause et désactive ses réglages.';

  @override
  String get screenTitle => 'Joue sur l\'écran';

  @override
  String get screenBody =>
      'Pas de piano sous la main ? Touche les notes du clavier à l\'écran pour construire chaque accord.';

  @override
  String get screenStep1 => 'Ouvre une leçon depuis l\'accueil.';

  @override
  String get screenStep2 =>
      'Touche chaque note de l\'accord : elles restent sélectionnées. Touche-la à nouveau pour la retirer.';

  @override
  String get screenStep3 =>
      'L\'accord est vérifié dès qu\'il a assez de notes.';

  @override
  String get screenNote =>
      'Astuce : réduis l\'étendue dans l\'onglet Clavier pour avoir des touches plus grandes.';
}
