import 'package:material_ui/material_ui.dart';

/// Nunito has no ♭ ♮ ♯: they come from this small bundled font.
const fontFallback = ['MusicSymbols'];

/// Chips and choice buttons use Roboto (bundled: not every phone has it).
const chipFontFamily = 'Roboto';

/// App colours, for dark and light themes.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.chipBorder,
    required this.cardBorder,
    required this.accent,
    required this.onAccent,
    required this.blue,
    required this.red,
    required this.green,
    required this.text,
    required this.muted,
    required this.staffLine,
    required this.keyWhite,
    required this.keyBlack,
    required this.keyboardBorder,
    required this.toggleOff,
    required this.navBar,
  });

  final Color background;
  final Color surface;
  final Color card;
  final Color chipBorder;
  final Color cardBorder;
  final Color accent;
  final Color onAccent;
  final Color blue;
  final Color red;
  final Color green;
  final Color text;
  final Color muted;
  final Color staffLine;
  final Color keyWhite;
  final Color keyBlack;
  final Color keyboardBorder;
  final Color toggleOff;
  final Color navBar;

  static const dark = AppColors(
    background: Color(0xFF113B53),
    surface: Color(0xFF072B43),
    card: Color(0xFF084B65),
    chipBorder: Color(0xFF001B23),
    cardBorder: Color(0xFF073642),
    accent: Color(0xFFFFBC2D),
    onAccent: Color(0xFF1B1B1B),
    blue: Color(0xFF268BD2),
    red: Color(0xFFDC322F),
    green: Color(0xFF3DBE6E),
    text: Color(0xFFEEF3F6),
    muted: Color(0xFF839EAF),
    staffLine: Color(0xFF094B65),
    keyWhite: Color(0xFFE3EAF0),
    keyBlack: Color(0xFF073542),
    keyboardBorder: Color(0xFF0B4A66),
    toggleOff: Color(0xFFA2B6C1),
    navBar: Color(0xFF082A43),
  );

  static const light = AppColors(
    background: Color(0xFFEEF3F6),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFD8E7F0),
    chipBorder: Color(0xFFC3D3DD),
    cardBorder: Color(0xFFC3D3DD),
    accent: Color(0xFFFFBC2D),
    onAccent: Color(0xFF1B1B1B),
    blue: Color(0xFF1F7BC0),
    red: Color(0xFFD32F2F),
    green: Color(0xFF2E9E57),
    text: Color(0xFF0B2A3C),
    muted: Color(0xFF5B7685),
    staffLine: Color(0xFFBFD3DE),
    keyWhite: Color(0xFFFFFFFF),
    keyBlack: Color(0xFF1E2A33),
    keyboardBorder: Color(0xFFC3D3DD),
    toggleOff: Color(0xFFB7C6CF),
    navBar: Color(0xFFFFFFFF),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) =>
      t < 0.5 ? this : (other as AppColors? ?? this);
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  final scheme = ColorScheme.fromSeed(seedColor: c.blue, brightness: brightness)
      .copyWith(
        primary: c.blue,
        secondary: c.accent,
        onSecondary: c.onAccent,
        surface: c.background,
        onSurface: c.text,
        error: c.red,
      );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: 'Nunito',
    fontFamilyFallback: fontFallback,
    scaffoldBackgroundColor: c.background,
    extensions: [c],
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: c.text, displayColor: c.text),
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 22,
        fontWeight: FontWeight.w400,
        color: c.text,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStatePropertyAll(c.surface),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.accent : c.toggleOff,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: c.blue,
      inactiveTrackColor: c.surface,
      thumbColor: c.blue,
      activeTickMarkColor: c.surface.withValues(alpha: 0.6),
      inactiveTickMarkColor: c.muted,
      overlayColor: c.blue.withValues(alpha: 0.15),
      showValueIndicator: ShowValueIndicator.never,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.navBar,
      indicatorColor: c.accent,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? c.onAccent : c.muted,
          size: 28,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: 'Nunito',
          fontSize: 14,
          color: s.contains(WidgetState.selected) ? c.accent : c.muted,
        ),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.muted.withValues(alpha: 0.4)),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.surface,
      contentTextStyle: TextStyle(fontFamily: 'Nunito', color: c.text),
      behavior: SnackBarBehavior.floating,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.background,
      modalBackgroundColor: c.background,
      shape: const RoundedRectangleBorder(),
      clipBehavior: Clip.antiAlias,
    ),
    dialogTheme: DialogThemeData(backgroundColor: c.surface),
  );
}
