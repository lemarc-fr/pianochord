import 'package:flutter/material.dart';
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
              const SizedBox(height: 24),
              Text(
                l10n.homeTitle,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.homeSubtitle,
                style: TextStyle(fontSize: 18, color: c.text),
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
                module: LessonModule.progressions,
                title: l10n.moduleProgressions,
                description: l10n.moduleProgressionsDescription,
                painter: ProgressionsIllustration(),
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
      padding: const EdgeInsets.only(bottom: 18),
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(34),
          side: BorderSide(color: c.chipBorder.withValues(alpha: 0.6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => LessonScreen(module: module)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(26, 26, 26, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 170,
                  width: double.infinity,
                  child: CustomPaint(painter: painter),
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.45,
                    letterSpacing: 0.3,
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
  return showModalBottomSheet<void>(
    context: context,
    builder: (context) => SafeArea(
      child: RadioGroup<ThemeMode>(
        groupValue: settings.themeMode,
        onChanged: (m) {
          if (m != null) settings.themeMode = m;
          Navigator.pop(context);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                l10n.navTheme,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final (mode, label) in [
              (ThemeMode.system, l10n.themeSystem),
              (ThemeMode.light, l10n.themeLight),
              (ThemeMode.dark, l10n.themeDark),
            ])
              RadioListTile<ThemeMode>(value: mode, title: Text(label)),
          ],
        ),
      ),
    ),
  );
}

Future<void> showLanguageSheet(BuildContext context) {
  final l10n = context.l10n;
  final settings = context.read<AppSettings>();
  return showModalBottomSheet<void>(
    context: context,
    builder: (context) => SafeArea(
      child: RadioGroup<String>(
        groupValue: settings.locale?.languageCode ?? '',
        onChanged: (code) {
          settings.locale = (code == null || code.isEmpty)
              ? null
              : Locale(code);
          Navigator.pop(context);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                l10n.navLanguage,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            RadioListTile<String>(value: '', title: Text(l10n.languageSystem)),
            const RadioListTile<String>(value: 'en', title: Text('English')),
            const RadioListTile<String>(value: 'fr', title: Text('Français')),
          ],
        ),
      ),
    ),
  );
}
