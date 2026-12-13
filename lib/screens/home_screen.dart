import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../platform/midi_source.dart';
import '../services/midi_service.dart';
import '../state/settings.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/illustrations.dart';
import 'devices_screen.dart';
import 'instructions_screen.dart';
import 'lesson_screen.dart';
import 'mic_settings_screen.dart';
import 'piano_config_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 10,
                children: [
                  AccentButton(
                    icon: Icons.mic_none_rounded,
                    label: l10n.microphone,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MicSettingsScreen(),
                      ),
                    ),
                  ),
                  AccentButton(
                    icon: Icons.menu_book_rounded,
                    label: l10n.instructions,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const InstructionsScreen(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 44),
              Text(
                l10n.homeTitle,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.homeSubtitle,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  letterSpacing: 0.5,
                  color: c.text,
                ),
              ),
              const SizedBox(height: 28),
              _ModuleCard(
                module: LessonModule.chords,
                title: l10n.moduleChords,
                description: l10n.moduleChordsDescription,
                painter: ChordsIllustration(),
              ),
              _ModuleCard(
                module: LessonModule.inversions,
                title: l10n.moduleInversions,
                description: l10n.moduleInversionsDescription,
                painter: InversionsIllustration(),
              ),
              _ModuleCard(
                module: LessonModule.slashChords,
                title: l10n.moduleSlashChords,
                description: l10n.moduleSlashChordsDescription,
                painter: SlashChordsIllustration(),
              ),
              _ModuleCard(
                module: LessonModule.progressions,
                title: l10n.moduleProgressions,
                description: l10n.moduleProgressionsDescription,
                painter: ProgressionsIllustration(),
              ),
              _ModuleCard(
                module: LessonModule.scales,
                title: l10n.moduleScales,
                description: l10n.moduleScalesDescription,
                painter: ScalesIllustration(),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const _BottomBar(),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.title,
    required this.description,
    required this.painter,
  });

  final LessonModule module;
  final String title;
  final String description;
  final CustomPainter painter;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => LessonScreen(module: module)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 136,
                  width: double.infinity,
                  child: CustomPaint(painter: painter),
                ),
                const SizedBox(height: 30),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    height: 1.27,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.43,
                    letterSpacing: 0.25,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final midi = context.watch<MidiService>();
    final device = midi.connected;
    return NavigationBar(
      selectedIndex: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: (i) {
        switch (i) {
          case 1:
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const DevicesScreen()));
          case 2:
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PianoConfigScreen()),
            );
          case 3:
            showThemeSheet(context);
          case 4:
            showLanguageSheet(context);
        }
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.home_rounded),
          label: l10n.navHome,
        ),
        NavigationDestination(
          icon: device == null
              ? Icon(
                  Icons.warning_rounded,
                  color: c.red.withValues(alpha: 0.55),
                )
              : Icon(
                  device.transport == MidiTransport.bluetooth
                      ? Icons.bluetooth_connected_rounded
                      : Icons.usb_rounded,
                ),
          label: l10n.navDevices,
        ),
        NavigationDestination(
          icon: const Icon(Icons.piano),
          label: l10n.navKeyboard,
        ),
        NavigationDestination(
          icon: const Icon(Icons.contrast_rounded),
          label: l10n.navTheme,
        ),
        NavigationDestination(
          icon: const Icon(Icons.language_rounded),
          label: l10n.navLanguage,
        ),
      ],
    );
  }
}

Future<void> showThemeSheet(BuildContext context) {
  final l10n = context.l10n;
  final settings = context.read<AppSettings>();
  return _showChoiceSheet<ThemeMode>(
    context,
    title: l10n.chooseTheme,
    selected: settings.themeMode,
    onSelected: (m) => settings.themeMode = m,
    choices: [
      (ThemeMode.light, Icons.brightness_5, l10n.themeLight),
      (ThemeMode.dark, Icons.brightness_3, l10n.themeDark),
      (ThemeMode.system, Icons.brightness_auto, l10n.themeSystem),
    ],
  );
}

Future<void> showLanguageSheet(BuildContext context) {
  final l10n = context.l10n;
  final settings = context.read<AppSettings>();
  return _showChoiceSheet<String>(
    context,
    title: l10n.navLanguage,
    selected: settings.locale?.languageCode ?? '',
    onSelected: (code) => settings.locale = code.isEmpty ? null : Locale(code),
    choices: [
      ('', Icons.language, l10n.languageSystem),
      ('en', Icons.language, 'English'),
      ('fr', Icons.language, 'Français'),
    ],
  );
}

/// Half-height sheet with a back arrow, a title and a list of choices; the
/// selected one is blue with a red check.
Future<void> _showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required T selected,
  required ValueChanged<T> onSelected,
  required List<(T, IconData, String)> choices,
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (context) {
      final c = context.colors;
      return SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 56,
              child: Row(
                children: [
                  SizedBox(
                    width: 56,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 22, color: c.text),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (final (value, icon, label) in choices)
                    Builder(
                      builder: (context) {
                        final isSelected = value == selected;
                        final color = isSelected ? c.blue : c.text;
                        return ListTile(
                          selected: isSelected,
                          leading: Icon(icon, color: color),
                          title: Text(
                            label,
                            style: TextStyle(
                              fontSize: 16,
                              letterSpacing: 0.5,
                              color: color,
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(Icons.check, color: c.red)
                              : null,
                          onTap: () {
                            onSelected(value);
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
