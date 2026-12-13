/// Everything the user chooses, saved on the device.
library;

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../music/chords.dart';
import '../music/notes.dart';
import '../music/progressions.dart';
import '../music/scales.dart';
import '../music/slash_chords.dart';

enum LessonModule { chords, inversions, slashChords, progressions, scales }

extension LessonModuleInfo on LessonModule {
  /// The microphone hears pitch classes only: it cannot check inversions or the
  /// bass of a slash chord.
  bool get supportsMicrophone =>
      this != LessonModule.inversions && this != LessonModule.slashChords;
}

enum HintMode { none, all, rootOnly, onWrong }

/// The choices of one lesson module.
class LessonSettings {
  LessonSettings({
    Set<int>? roots,
    this.accidentals = Accidentals.sharps,
    Set<QualityGroup>? qualities,
    Set<int>? inversions,
    Set<Progression>? progressions,
    this.sevenths = false,
    Set<ScaleType>? scales,
    Set<ScaleDirection>? scaleDirections,
    Set<SlashBass>? slashBasses,
    this.hints = HintMode.all,
    this.strict = false,
    this.moveOnWrong = false,
    this.hintsBaseOctaveOnly = false,
  }) : roots = roots ?? {0, 2, 4, 5, 7, 9, 11},
       qualities = qualities ?? {QualityGroup.major},
       inversions = inversions ?? {0, 1, 2},
       progressions = progressions ?? Progression.values.toSet(),
       scales = scales ?? {ScaleType.major},
       scaleDirections = scaleDirections ?? {ScaleDirection.up},
       slashBasses =
           slashBasses ??
           {SlashBass.second, SlashBass.fourth, SlashBass.flatSeventh};

  /// Pitch classes used as roots (keys for progressions).
  final Set<int> roots;
  final Accidentals accidentals;
  final Set<QualityGroup> qualities;

  /// Inversions module: 0 = root position … 3 = third inversion.
  final Set<int> inversions;

  /// Progressions module.
  final Set<Progression> progressions;
  final bool sevenths;

  /// Scales module.
  final Set<ScaleType> scales;
  final Set<ScaleDirection> scaleDirections;

  /// Slash Chords module.
  final Set<SlashBass> slashBasses;

  final HintMode hints;
  final bool strict;
  final bool moveOnWrong;
  final bool hintsBaseOctaveOnly;

  LessonSettings copyWith({
    Set<int>? roots,
    Accidentals? accidentals,
    Set<QualityGroup>? qualities,
    Set<int>? inversions,
    Set<Progression>? progressions,
    bool? sevenths,
    Set<ScaleType>? scales,
    Set<ScaleDirection>? scaleDirections,
    Set<SlashBass>? slashBasses,
    HintMode? hints,
    bool? strict,
    bool? moveOnWrong,
    bool? hintsBaseOctaveOnly,
  }) => LessonSettings(
    roots: roots ?? this.roots,
    accidentals: accidentals ?? this.accidentals,
    qualities: qualities ?? this.qualities,
    inversions: inversions ?? this.inversions,
    progressions: progressions ?? this.progressions,
    sevenths: sevenths ?? this.sevenths,
    scales: scales ?? this.scales,
    scaleDirections: scaleDirections ?? this.scaleDirections,
    slashBasses: slashBasses ?? this.slashBasses,
    hints: hints ?? this.hints,
    strict: strict ?? this.strict,
    moveOnWrong: moveOnWrong ?? this.moveOnWrong,
    hintsBaseOctaveOnly: hintsBaseOctaveOnly ?? this.hintsBaseOctaveOnly,
  );

  Map<String, Object?> toJson() => {
    'roots': roots.toList()..sort(),
    'accidentals': accidentals.name,
    'qualities': [for (final q in qualities) q.name],
    'inversions': inversions.toList()..sort(),
    'progressions': [for (final p in progressions) p.name],
    'sevenths': sevenths,
    'scales': [for (final s in scales) s.name],
    'scaleDirections': [for (final d in scaleDirections) d.name],
    'slashBasses': [for (final b in slashBasses) b.name],
    'hints': hints.name,
    'strict': strict,
    'moveOnWrong': moveOnWrong,
    'hintsBaseOctaveOnly': hintsBaseOctaveOnly,
  };

  static LessonSettings fromJson(Map<String, Object?> j, LessonSettings d) {
    T byName<T extends Enum>(List<T> values, Object? name, T fallback) =>
        values.where((v) => v.name == name).firstOrNull ?? fallback;
    Set<T> names<T extends Enum>(
      List<T> values,
      Object? list,
      Set<T> fallback,
    ) {
      if (list is! List) return fallback;
      final s = {for (final n in list) ...values.where((v) => v.name == n)};
      return s.isEmpty ? fallback : s;
    }

    Set<int> ints(Object? list, Set<int> fallback) {
      if (list is! List) return fallback;
      final s = list.whereType<int>().toSet();
      return s.isEmpty ? fallback : s;
    }

    return LessonSettings(
      roots: ints(j['roots'], d.roots),
      accidentals: byName(Accidentals.values, j['accidentals'], d.accidentals),
      qualities: names(QualityGroup.values, j['qualities'], d.qualities),
      inversions: ints(j['inversions'], d.inversions),
      progressions: names(
        Progression.values,
        j['progressions'],
        d.progressions,
      ),
      sevenths: j['sevenths'] as bool? ?? d.sevenths,
      scales: names(ScaleType.values, j['scales'], d.scales),
      scaleDirections: names(
        ScaleDirection.values,
        j['scaleDirections'],
        d.scaleDirections,
      ),
      slashBasses: names(SlashBass.values, j['slashBasses'], d.slashBasses),
      hints: byName(HintMode.values, j['hints'], d.hints),
      strict: j['strict'] as bool? ?? d.strict,
      moveOnWrong: j['moveOnWrong'] as bool? ?? d.moveOnWrong,
      hintsBaseOctaveOnly:
          j['hintsBaseOctaveOnly'] as bool? ?? d.hintsBaseOctaveOnly,
    );
  }

  static LessonSettings defaultsFor(LessonModule module) => switch (module) {
    LessonModule.chords => LessonSettings(),
    LessonModule.inversions => LessonSettings(
      qualities: {QualityGroup.major, QualityGroup.minor},
    ),
    LessonModule.progressions => LessonSettings(roots: {0, 5, 7}),
    LessonModule.slashChords => LessonSettings(
      qualities: {QualityGroup.major, QualityGroup.minor},
    ),
    LessonModule.scales => LessonSettings(
      scales: {ScaleType.major, ScaleType.naturalMinor},
    ),
  };
}

class AppSettings extends ChangeNotifier {
  AppSettings({this._prefs});

  final SharedPreferences? _prefs;

  ThemeMode _themeMode = ThemeMode.dark;
  Locale? _locale;
  int _rangeLow = 48;
  int _rangeHigh = 79;
  int _middleC = 60;
  bool _soundOn = true;
  bool _micEnabled = true;
  double _sensitivity = 25;
  double _minScore = 65;
  double _noiseFloorDb = -70;
  final Map<LessonModule, LessonSettings> _lessons = {
    for (final m in LessonModule.values) m: LessonSettings.defaultsFor(m),
  };

  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;

  /// Keys shown on the screen keyboard (MIDI numbers).
  int get rangeLow => _rangeLow;
  int get rangeHigh => _rangeHigh;

  /// Hints are drawn from the octave starting at this C.
  int get middleC => _middleC;
  bool get soundOn => _soundOn;

  bool get micEnabled => _micEnabled;

  /// 0–100: higher hears quieter playing.
  double get sensitivity => _sensitivity;

  /// 0–100: how closely the sound must match a chord.
  double get minScore => _minScore;

  /// Room noise measured by auto-calibration (dBFS).
  double get noiseFloorDb => _noiseFloorDb;

  /// Sounds below this level (dBFS) are ignored.
  double get gateDb => _noiseFloorDb + 6 + (1 - _sensitivity / 100) * 30;

  LessonSettings lesson(LessonModule m) => _lessons[m]!;

  static const _key = 'settings.v1';

  static Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final s = AppSettings(prefs: prefs);
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        s._fromJson(jsonDecode(raw) as Map<String, Object?>);
      } catch (_) {
        // Unreadable settings: keep the defaults.
      }
    }
    return s;
  }

  void _fromJson(Map<String, Object?> j) {
    _themeMode =
        ThemeMode.values.where((m) => m.name == j['themeMode']).firstOrNull ??
        _themeMode;
    final loc = j['locale'];
    _locale = loc is String && loc.isNotEmpty ? Locale(loc) : null;
    _rangeLow = j['rangeLow'] as int? ?? _rangeLow;
    _rangeHigh = j['rangeHigh'] as int? ?? _rangeHigh;
    _middleC = j['middleC'] as int? ?? _middleC;
    _soundOn = j['soundOn'] as bool? ?? _soundOn;
    _micEnabled = j['micEnabled'] as bool? ?? _micEnabled;
    _sensitivity = (j['sensitivity'] as num?)?.toDouble() ?? _sensitivity;
    _minScore = (j['minScore'] as num?)?.toDouble() ?? _minScore;
    _noiseFloorDb = (j['noiseFloorDb'] as num?)?.toDouble() ?? _noiseFloorDb;
    final lessons = j['lessons'];
    if (lessons is Map) {
      for (final m in LessonModule.values) {
        final l = lessons[m.name];
        if (l is Map) {
          _lessons[m] = LessonSettings.fromJson(
            l.cast<String, Object?>(),
            LessonSettings.defaultsFor(m),
          );
        }
      }
    }
    if (_rangeHigh - _rangeLow < 12) {
      _rangeLow = 48;
      _rangeHigh = 79;
    }
  }

  Map<String, Object?> _toJson() => {
    'themeMode': _themeMode.name,
    'locale': _locale?.languageCode ?? '',
    'rangeLow': _rangeLow,
    'rangeHigh': _rangeHigh,
    'middleC': _middleC,
    'soundOn': _soundOn,
    'micEnabled': _micEnabled,
    'sensitivity': _sensitivity,
    'minScore': _minScore,
    'noiseFloorDb': _noiseFloorDb,
    'lessons': {for (final e in _lessons.entries) e.key.name: e.value.toJson()},
  };

  void _changed() {
    notifyListeners();
    _prefs?.setString(_key, jsonEncode(_toJson()));
  }

  set themeMode(ThemeMode v) {
    _themeMode = v;
    _changed();
  }

  set locale(Locale? v) {
    _locale = v;
    _changed();
  }

  void setRange(int low, int high) {
    _rangeLow = low;
    _rangeHigh = high;
    _changed();
  }

  set middleC(int v) {
    _middleC = v;
    _changed();
  }

  set soundOn(bool v) {
    _soundOn = v;
    _changed();
  }

  set micEnabled(bool v) {
    _micEnabled = v;
    _changed();
  }

  set sensitivity(double v) {
    _sensitivity = v.clamp(0, 100);
    _changed();
  }

  set minScore(double v) {
    _minScore = v.clamp(0, 100);
    _changed();
  }

  set noiseFloorDb(double v) {
    _noiseFloorDb = v.clamp(-100, -20);
    _changed();
  }

  void setLesson(LessonModule m, LessonSettings s) {
    _lessons[m] = s;
    _changed();
  }
}
