# Piano Chords (pianochord)

A personal piano chord trainer. The app shows a chord, you play it, it tells you whether
it was right. It hears your **real piano through the microphone**, or reads a **USB /
Bluetooth MIDI keyboard**, or lets you tap an **on-screen keyboard**. Built with Flutter
for Android and the web, in English and French.

- [Modules and settings](#modules-and-settings)
- [Microphone chord recognition](#microphone-chord-recognition)
- [MIDI keyboards](#midi-keyboards)
- [Packages: why each one is here](#packages-why-each-one-is-here)
- [Android build settings](#android-build-settings)
- [Builds and deployment (CI)](#builds-and-deployment-ci)
- [Tests](#tests)

## Modules and settings

| Module | What you play | Inputs |
|---|---|---|
| **Chords** | Random chords from the roots and qualities you choose | Microphone, MIDI, on-screen |
| **Inversions** | Chords in root position, 1st, 2nd (and 3rd for sevenths) inversion, written as slash chords (`C/E`); the lowest note must be the right one | MIDI, on-screen (the microphone cannot hear inversions) |
| **Progressions** | I–IV–V–I, I–V–vi–IV, ii–V–I, I–vi–IV–V, vi–IV–I–V, vi–ii–V–I in the keys you choose, triads or seventh chords, spelled in the key (F major → B♭) | Microphone, MIDI, on-screen |

Lesson settings (gear icon in a lesson, saved per module):

- **Root** / **Keys**: sharps (or flats) above the naturals, like a keyboard; *All* selects
  a whole row.
- **Accidental notation**: `C#` or `D♭`.
- **Chord Qualities**: Major, Major Seventh, Minor, Diminished, Augmented, Suspended (sus2
  and sus4), Seventh, Minor Seventh, Half-diminished, Diminished Seventh.
- **Show Hints**: none, all notes, root only, or only after a wrong attempt. Hints are
  drawn from the octave of *middle C* (strong) and in the other octaves that fit (faded),
  unless **Show Hints Only on Base Octave** is on.
- **Strict Mode**: the exact close voicing of the asked inversion, nothing doubled.
  Otherwise any voicing in any octave counts (Inversions still checks the lowest note).
- **Move On Wrong**: go to the next chord after a wrong attempt.

Other screens: **Keyboard** (key range shown on screen, middle C, *Auto Setup* from the
lowest and highest keys of a MIDI keyboard), **Devices**, **Theme** (system / light /
dark), **Language** (system / English / French), **Microphone** and **Instructions**.

## Microphone chord recognition

Everything runs on the device; audio is never recorded or sent. Code in `lib/audio/`.

1. **Capture** (`lib/platform/mic_source*.dart`): 44.1 kHz mono. Android uses
   `AudioRecord` with the `VOICE_RECOGNITION` source (no automatic gain, no noise
   suppression, see `MicrophoneChannel.kt`); the web uses `getUserMedia` with echo
   cancellation, noise suppression and auto gain turned off.
2. **Notes** (`chord_analyzer.dart`), every 46 ms on the last 186 ms of audio (8192-point
   FFT): spectral peaks, then an iterative multi-pitch estimate. Each candidate note
   (C2–C7) is scored by the peaks found at its partials, allowing for piano string
   stiffness (partial *h* at *h·f0·√(1+B·h²)*). The best note is kept, the expected part
   of its partials is removed (median of the neighbouring partials, so a partial shared
   with another note is only partly removed), and so on. This is what keeps the 3rd and
   5th partials of a single note from looking like a chord.
3. **Chord score**: the notes' pitch classes are compared with all 132 chords (12 roots ×
   11 qualities); 100 = exactly the chord's notes, about 60 = a triad missing a note,
   about 0 = a single note. Chords with the same notes (C aug = E aug, Csus2 = Gsus4) score
   the same and are accepted for each other.
4. **Attempts** (`chord_detector.dart`): a chord counts once, when heard steadily for about
   0.15 s after a new attack. Nothing more counts until the sound stops, fades 20 dB below
   its peak, or a new attack (+6 dB) is heard. That is why the instructions say to release
   a chord before playing it again. While the app plays its own sound, the microphone is
   ignored.

Settings (**Microphone** screen): **Sensitivity** sets how loud a sound must be (relative
to the room noise); **Minimum chord score** sets how close the match must be (65 by
default). **Auto-calibrate** measures 2 s of silence, then a held chord, and sets both the
noise floor and the sensitivity. The screen shows the input level (yellow tick = level
that counts), the candidate chords with their scores, and the chords recognized.

Measured on synthetic piano audio through a simulated phone microphone (deep bass rolled
off, room noise): 99.6 % of 792 chords recognized as the right notes, 98.9 % above the
default score; single notes never pass, two-note intervals pass about 2 % of the time
(`test/audio/chord_analyzer_test.dart`).

## MIDI keyboards

- **Android** (`MidiChannel.kt`, `android.media.midi`): USB keyboards connect by
  themselves when plugged in. Bluetooth LE MIDI keyboards are found with *Search
  Bluetooth MIDI* in **Devices** (asks for the nearby devices permission) and connected
  from the list — do not pair them in the system Bluetooth settings.
- **Web** (Web MIDI, Chrome/Edge): opening **Devices** asks for MIDI access; a plugged
  keyboard then connects by itself. Bluetooth keyboards must be paired with the system
  first.

While a MIDI keyboard is connected, microphone recognition is paused.

## Packages: why each one is here

Declared in [pubspec.yaml](pubspec.yaml). The microphone, MIDI and screen-on features are
written directly in the app (`android/app/src/main/kotlin/…`, `lib/platform/`) instead of
plugins, so no package can break the Android build (see below).

| Package | Why it is needed | Used in |
|---|---|---|
| `material_ui` | Material widgets and the French / English texts of Flutter's own widgets (moved out of the Flutter SDK in 3.47; brings `cupertino_ui` and `flutter_localizations`). Our texts are in `lib/l10n/*.arb`. | every screen, `lib/app.dart` |
| `intl` | Required by the generated translation code. | `lib/l10n/app_localizations*.dart` (generated) |
| `provider` | Shares the settings, microphone, MIDI and sound services with every screen. | almost everywhere |
| `shared_preferences` | Saves the settings and lesson choices on the device. | `lib/state/settings.dart` |
| `audioplayers` | Plays the notes and chords, synthesized by `lib/audio/piano_synth.dart` (no audio files). | `lib/services/sound_service.dart` |
| `web` | Browser APIs for the web build: microphone (Web Audio) and Web MIDI. | `lib/platform/*_web.dart` |
| `flutter_test`, `fake_async`, `flutter_lints` (dev) | Tests and code rules. | `test/` |

Fonts: *Nunito* (`assets/fonts/`, OFL) and a 1.6 KB subset of *Noto Sans Symbols* with
only ♭ ♮ ♯, which Nunito lacks (OFL). App icon: `tool/icon/` renders it from the Chords
illustration (`flutter test tool/icon/render_icon_test.dart && python3 tool/icon/make_icons.py`).

## Android build settings

Same setup as loup_garou. When updating, use the latest **stable** versions and keep the
CI on the same Flutter version as your machine (`flutter --version`).

| What | File | Current |
|---|---|---|
| Flutter version (CI) | `.github/workflows/build_mobile.yml` and `build_web.yml` → `FLUTTER_VERSION` | 3.50.3 |
| Gradle | `android/gradle/wrapper/gradle-wrapper.properties` | 9.8.1 |
| Android Gradle Plugin | `android/settings.gradle.kts` → `com.android.application` | 9.4.1 |
| Kotlin | `android/settings.gradle.kts` → `org.jetbrains.kotlin.android` | 2.4.21 |
| AGP options | `android/gradle.properties` | `android.newDsl=false`, `android.builtInKotlin=true` |

`android.newDsl=false` is required while stable Flutter's Gradle plugin uses the old DSL.
`android.builtInKotlin=true`: AGP 9 compiles the app's Kotlin itself; a package applying
`kotlin-android` would break the build (see loup_garou's README for the workaround).

Release signing reads `android/key.properties` (written by the CI from the secrets).
Without it, release builds are signed with the debug key, so `flutter run --release`
works locally.

## Builds and deployment (CI)

Both workflows run on every push and by hand (*workflow_dispatch*), with the same
repository secrets as loup_garou:

| Workflow | Does | Secrets |
|---|---|---|
| **Build Mobile** (`build_mobile.yml`) | `flutter analyze`, `flutter test`, signed AAB, universal APK (bundletool), copies both to `/home/Marc/build/pianochord/` on the server, and keeps the APK as the run's `pianochord-apk` artifact (7 days) | `KEYSTORE`, `KEYSTORE_PASSWORD`, `KEYSTORE_KEY_PASSWORD`, `KEYSTORE_KEY_NAME`, `PRIVATE_SSH_KEY_MARC` |
| **Build Web** (`build_web.yml`) | `flutter build web --release --wasm`, copied to `/srv/web/pianochord/` | `PRIVATE_SSH_KEY` |

The web build uses the default base href `/`, like loup_garou: serve it at the root of a
(sub)domain, over HTTPS (browsers only give the microphone to secure pages).

## Tests

```sh
flutter analyze && flutter test       # everything (~2 min)
flutter test test/audio               # chord recognition only
SCREENSHOT_DIR=build/screenshots flutter test test/screenshots   # PNGs of the main screens
```

| Where | What it checks |
|---|---|
| `test/audio/chord_analyzer_test.dart` | Every quality on every root in several voicings, single notes and intervals, silence, decayed chords — synthesized piano through a simulated phone microphone. |
| `test/audio/chord_detector_test.dart` | Attempts over time: a held chord counts once, release and replay counts twice, re-strike, a C–G–Am–F sequence, target right/wrong, gate, single note. |
| `test/music/` | Note names, chord symbols, voicings, inversions, strict / bass checks, progressions and their spelling. |
| `test/state/lesson_controller_test.dart` | Chord generation, on-screen and MIDI attempts, move on wrong, hints (as in the original screenshots: G4 B4 D5 strong, G3 B3 D4 faded), settings saved and reloaded. |
| `test/widgets/mic_lesson_test.dart` | Synthesized piano audio through a fake microphone into a real lesson screen: right and wrong chords counted; MIDI pauses the microphone; refused microphone. |
| `test/widgets/screens_test.dart` | Every screen opens without error or overflow, in English and French, on 360 and 411 dp wide phones. |
| `test/platform/mic_source_native_test.dart` | Android microphone bytes converted to samples, including when the platform channel hands them over at an odd offset. |

### Testing the microphone on an emulator

`tool/mic_inject/` feeds audio straight into an Android emulator's virtual microphone
(gRPC `injectAudio`), so the whole path — `AudioRecord`, the platform channel and the
recognizer — runs without a piano or a real microphone.

```sh
# Emulator with its gRPC API (token auth; the host microphone is not needed)
emulator -avd <avd> -grpc 8554 -grpc-use-token
# Once: the Node gRPC client
(cd tool/mic_inject && npm install)
# A chord as a WAV (MIDI notes, default C major 48,52,55,60 at 48 kHz)
dart run tool/mic_inject/chord_wav.dart tool/mic_inject/am.wav 45,57,60,64
# Open the Microphone screen (or a lesson) in the app, then:
node tool/mic_inject/inject.js tool/mic_inject/am.wav
```

The injector reads the emulator's port and token from its discovery file
(`%TEMP%/avd/running/pid_*.ini`), finds the protos in `$ANDROID_SDK_ROOT/emulator/lib`,
and turns the host microphone off while injecting (only one microphone can be active).
The app must be recording: the emulator only takes audio while the guest reads the
microphone, so the injector waits otherwise. Only one injector can run at a time.
