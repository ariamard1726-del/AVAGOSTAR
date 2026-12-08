# Flutter migration — staged implementation

## Target architecture

- Flutter/Dart owns the application UI, navigation, application state, persistence and feature workflows.
- The existing C++20 engine, FFmpeg, Oboe, TagLib, Rubber Band and ONNX components remain native.
- Flutter calls a versioned C ABI through `dart:ffi`; JNI is retained only while the Kotlin application is still supported during the transition.
- Android-specific capabilities (SAF/media picker, MediaStore output publishing, runtime permissions, foreground work and ringtone integration) require Flutter plugins or a small platform-channel plugin. They are not replaced by the FFI audio API.

## Implemented first increment

- Added `app/src/main/cpp/ffi/TarangFxFfi.h/.cpp`, a versioned C ABI for initialization, media probing, waveform peak extraction, remux planning/execution, project rendering, playback, metadata/cover art, recording controls and denoiser availability. Returned buffers have explicit caller-owned allocation and a matching free function; exceptions are caught before crossing the C ABI.
- Added the FFI source to the current native CMake target without removing the JNI bridge.
- Added the standalone Dart binding package at `flutter/native_bridge/`. It checks the C ABI version and wraps native allocations/errors. GitHub CI now runs `dart pub get` and `dart analyze` on this package.

This is migration groundwork, **not a Flutter replacement app**. The current Kotlin app remains the production application until feature parity and device testing are complete.

## Remaining migration phases

1. **Build host and native packaging:** create the Flutter Android host; package the CMake target for arm64-v8a and x86_64; wire Oboe and ONNX Runtime dependencies; extract models to app storage. Verify JNI and FFI coexistence before switching any production entry points.
2. **Domain/data layer:** port the Kotlin project, clip, DSP and export JSON contracts to Dart with golden contract tests. Replace Room/DataStore repositories with Dart equivalents while preserving schema and draft compatibility.
3. **Platform integration:** implement SAF selection/read grants, MediaStore output creation, audio permissions, foreground export/recording, notifications, ringtone setting, locale handling and share/open-with intents via plugins/platform channels.
4. **Feature parity:** port import/library, trim, merge, split, multitrack mix/undo, recording, conversion/remux, tag editing, denoise and FX/EQ in small independently tested slices.
5. **Release gate:** run Dart analysis/tests, native DSP/FFI tests, Android unit and instrumentation suites, audio regression tests, and manual install/play/export/record smoke tests on arm64 devices. Remove the Kotlin app only after these gates pass.

## Validation limitation

The workspace used for this change has no Flutter/Dart, Java/JDK, Android SDK, CMake or C++ compiler available. Therefore the new bindings have not been compiled or run here, and the legacy app has not been built as part of this migration increment. Do not distribute an APK on the basis of this scaffold alone.
