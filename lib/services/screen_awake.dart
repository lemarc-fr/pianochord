import 'package:flutter/services.dart';

/// Keeps the screen on during a lesson (Android; elsewhere nothing happens).
Future<void> keepScreenOn(bool on) async {
  try {
    await const MethodChannel('pianochord/screen')
        .invokeMethod<void>('keepOn', on);
  } on MissingPluginException {
    // Web, tests.
  } on PlatformException {
    // Ignore.
  }
}
