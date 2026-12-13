import 'package:flutter/widgets.dart';

import '../music/chords.dart';
import '../platform/midi_source.dart';
import '../state/settings.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension AppLocalizationsLabels on AppLocalizations {
  String qualityGroup(QualityGroup g) => switch (g) {
    QualityGroup.major => qualityMajor,
    QualityGroup.major7 => qualityMajor7,
    QualityGroup.minor => qualityMinor,
    QualityGroup.diminished => qualityDiminished,
    QualityGroup.augmented => qualityAugmented,
    QualityGroup.suspended => qualitySuspended,
    QualityGroup.seventh => qualitySeventh,
    QualityGroup.minor7 => qualityMinor7,
    QualityGroup.halfDiminished => qualityHalfDiminished,
    QualityGroup.diminished7 => qualityDiminished7,
  };

  String inversionChip(int i) => switch (i) {
    0 => inversionRoot,
    1 => inversionFirst,
    2 => inversionSecond,
    _ => inversionThird,
  };

  String inversionCaption(int i) => switch (i) {
    0 => inversionLabelRoot,
    1 => inversionLabel1,
    2 => inversionLabel2,
    _ => inversionLabel3,
  };

  String moduleName(LessonModule m) => switch (m) {
    LessonModule.chords => moduleChords,
    LessonModule.inversions => moduleInversions,
    LessonModule.progressions => moduleProgressions,
  };

  String transport(MidiTransport t) => switch (t) {
    MidiTransport.usb => transportUsb,
    MidiTransport.bluetooth => transportBluetooth,
    MidiTransport.other => transportOther,
  };
}
