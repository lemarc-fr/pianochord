import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'l10n/l10n.dart';
import 'screens/home_screen.dart';
import 'state/settings.dart';
import 'theme/app_theme.dart';

class PianoChordApp extends StatelessWidget {
  const PianoChordApp({super.key, this.home});

  /// For tests: another first screen.
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // App strings, then Material, Cupertino and widgets translations.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home ?? const HomeScreen(),
    );
  }
}
