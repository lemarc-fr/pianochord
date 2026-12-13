import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pianochord/platform/midi_source.dart';
import 'package:pianochord/screens/lesson_screen.dart';
import 'package:pianochord/state/settings.dart';

import '../support/fakes.dart';

Future<void> goBack(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
}

/// Every screen opens without errors or overflow, in English and French, on a small
/// and a regular phone.
void main() {
  for (final locale in const [Locale('en'), Locale('fr')]) {
    for (final size in const [Size(360, 740), Size(411, 891)]) {
      final name = '${locale.languageCode} ${size.width.toInt()}';

      testWidgets('home and its destinations ($name)', (tester) async {
        setPhoneSize(tester, size: size);
        final app = await TestApp.create(locale: locale);
        await tester.pumpWidget(app.widget());
        await tester.pumpAndSettle();
        expect(find.byType(NavigationBar), findsOneWidget);

        Future<void> openAndBack(Finder target) async {
          await tester.ensureVisible(target);
          await tester.tap(target);
          await tester.pumpAndSettle();
          await goBack(tester);
          await tester.pumpAndSettle();
        }

        // Instructions, all four ways to play, with details open.
        await tester.tap(find.byIcon(Icons.menu_book_rounded));
        await tester.pumpAndSettle();
        for (final icon in [
          Icons.usb_rounded,
          Icons.bluetooth_rounded,
          Icons.piano,
          Icons.mic_rounded,
        ]) {
          await tester.drag(find.byType(ListView), const Offset(0, 4000));
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(icon).first);
          await tester.pumpAndSettle();
          final more = find.byIcon(Icons.keyboard_arrow_down_rounded);
          await tester.dragUntilVisible(
            more,
            find.byType(ListView),
            const Offset(0, -150),
          );
          await tester.pumpAndSettle();
          await tester.tap(more);
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        await openAndBack(
          find.byIcon(Icons.mic_none_rounded).first,
        ); // Microphone screen
        await tester.tap(find.byIcon(Icons.piano).last); // Keyboard tab
        await tester.pumpAndSettle();
        expect(find.byType(RangeSlider), findsOneWidget);
        await goBack(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.warning_rounded)); // Devices tab
        await tester.pumpAndSettle();
        await goBack(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.contrast_rounded)); // Theme
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.language_rounded)); // Language
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
      });

      for (final module in LessonModule.values) {
        testWidgets('${module.name} lesson and its settings ($name)', (
          tester,
        ) async {
          setPhoneSize(tester, size: size);
          final app = await TestApp.create(locale: locale);
          await tester.pumpWidget(
            app.widget(home: LessonScreen(module: module)),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(Icons.settings_outlined));
          await tester.pumpAndSettle();
          // Scroll to the end of the settings.
          await tester.drag(find.byType(ListView), const Offset(0, -2000));
          await tester.pumpAndSettle();
          await goBack(tester);
          await tester.pumpAndSettle();
          if (module.supportsMicrophone) {
            await tester.tap(find.byIcon(Icons.mic_rounded));
            await tester.pumpAndSettle();
            await tester.drag(find.byType(ListView), const Offset(0, -2000));
            await tester.pumpAndSettle();
            await goBack(tester);
            await tester.pumpAndSettle();
          }
        });
      }
    }
  }

  testWidgets('devices screen lists and connects a keyboard', (tester) async {
    setPhoneSize(tester);
    final app = await TestApp.create();
    app.midiSource.list = [
      const MidiDeviceInfo(
        id: 'ble:1',
        name: 'Piano BT',
        transport: MidiTransport.bluetooth,
      ),
    ];
    await tester.pumpWidget(app.widget());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.warning_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Piano BT'), findsOneWidget);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    expect(find.text('Bluetooth · Connected'), findsOneWidget);
    expect(app.mic.status.name, isNot('listening'));
  });
}
