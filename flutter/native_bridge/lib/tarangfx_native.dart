import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

/// A thin binding over TarangFX's versioned C ABI.
///
/// The library must be packaged as `libtarangfx.so` for the current process ABI. Calls which
/// inspect media or render audio are synchronous native calls: do not invoke them on Flutter's
/// UI isolate. Playback control and atomic state reads are intended for the control isolate.
final class TarangFxNative {
  TarangFxNative({DynamicLibrary? library})
      : _library = library ?? DynamicLibrary.open('libtarangfx.so') {
    _apiVersion = _library.lookupFunction<_Int32Native, _Int32Dart>(
      'tfx_ffi_api_version',
    );
    _free = _library.lookupFunction<_FreeNative, _FreeDart>('tfx_ffi_free');
    _initialize = _library.lookupFunction<_InitializeNative, _InitializeDart>(
      'tfx_ffi_initialize',
    );
    _probe = _library.lookupFunction<_ProbeNative, _ProbeDart>('tfx_ffi_probe_json');
    _extractPeaks = _library.lookupFunction<_ExtractPeaksNative, _ExtractPeaksDart>(
      'tfx_ffi_extract_peaks',
    );
    _planRemux = _library.lookupFunction<_ProbeNative, _ProbeDart>('tfx_ffi_plan_remux_json');
    _remux = _library.lookupFunction<_RemuxNative, _RemuxDart>('tfx_ffi_remux');
    _render = _library.lookupFunction<_RenderNative, _RenderDart>('tfx_ffi_render');
    _readTags = _library.lookupFunction<_ReadTagsNative, _ReadTagsDart>('tfx_ffi_read_tags_json');
    _readCover = _library.lookupFunction<_ReadCoverNative, _ReadCoverDart>('tfx_ffi_read_cover');
    _writeTags = _library.lookupFunction<_WriteTagsNative, _WriteTagsDart>('tfx_ffi_write_tags');
    _recStart = _library.lookupFunction<_RecStartNative, _RecStartDart>('tfx_ffi_rec_start');
    _recPause = _library.lookupFunction<_VoidNative, _VoidDart>('tfx_ffi_rec_pause');
    _recResume = _library.lookupFunction<_VoidNative, _VoidDart>('tfx_ffi_rec_resume');
    _recStop = _library.lookupFunction<_Int64Native, _Int64Dart>('tfx_ffi_rec_stop');
    _recSetGain = _library.lookupFunction<_RecSetGainNative, _RecSetGainDart>('tfx_ffi_rec_set_gain');
    _recLevel = _library.lookupFunction<_FloatNative, _FloatDart>('tfx_ffi_rec_level');
    _recPosition = _library.lookupFunction<_Int64Native, _Int64Dart>('tfx_ffi_rec_position_us');
    _recIsActive = _library.lookupFunction<_Int32Native, _Int32Dart>('tfx_ffi_rec_is_active');
    _recSetDenoise = _library.lookupFunction<_Int32VoidNative, _Int32VoidDart>(
      'tfx_ffi_rec_set_live_denoise',
    );
    _recDrainPeaks = _library.lookupFunction<_RecDrainPeaksNative, _RecDrainPeaksDart>(
      'tfx_ffi_rec_drain_peaks',
    );
    _denoiseAvailable = _library.lookupFunction<_UpdateJsonNative, _UpdateJsonDart>(
      'tfx_ffi_denoise_available',
    );
    _setProject = _library.lookupFunction<_SetProjectNative, _SetProjectDart>(
      'tfx_ffi_engine_set_project',
    );
    _clear = _library.lookupFunction<_VoidNative, _VoidDart>('tfx_ffi_engine_clear');
    _play = _library.lookupFunction<_VoidNative, _VoidDart>('tfx_ffi_engine_play');
    _pause = _library.lookupFunction<_VoidNative, _VoidDart>('tfx_ffi_engine_pause');
    _seek = _library.lookupFunction<_SeekNative, _SeekDart>('tfx_ffi_engine_seek_us');
    _position = _library.lookupFunction<_Int64Native, _Int64Dart>(
      'tfx_ffi_engine_position_us',
    );
    _duration = _library.lookupFunction<_Int64Native, _Int64Dart>(
      'tfx_ffi_engine_duration_us',
    );
    _isPlaying = _library.lookupFunction<_Int32Native, _Int32Dart>(
      'tfx_ffi_engine_is_playing',
    );
    _sampleRate = _library.lookupFunction<_Int32Native, _Int32Dart>(
      'tfx_ffi_engine_sample_rate',
    );
    _setPlayRange = _library.lookupFunction<_SetPlayRangeNative, _SetPlayRangeDart>(
      'tfx_ffi_engine_set_play_range',
    );
    _setSkipRange = _library.lookupFunction<_SetSkipRangeNative, _SetSkipRangeDart>(
      'tfx_ffi_engine_set_skip_range',
    );
    _updateClip = _library.lookupFunction<_UpdateJsonNative, _UpdateJsonDart>(
      'tfx_ffi_engine_update_clip',
    );
    _setMasterDsp = _library.lookupFunction<_UpdateJsonNative, _UpdateJsonDart>(
      'tfx_ffi_engine_set_master_dsp',
    );
    _setTrackState = _library.lookupFunction<_SetTrackNative, _SetTrackDart>(
      'tfx_ffi_engine_set_track_state',
    );

    final version = _apiVersion();
    if (version != supportedAbiVersion) {
      throw UnsupportedError(
        'Native TarangFX ABI $version is incompatible with Dart binding '
        '$supportedAbiVersion.',
      );
    }
  }

  static const supportedAbiVersion = 1;
  final DynamicLibrary _library;

  late final _Int32Dart _apiVersion;
  late final _FreeDart _free;
  late final _InitializeDart _initialize;
  late final _ProbeDart _probe;
  late final _ExtractPeaksDart _extractPeaks;
  late final _ProbeDart _planRemux;
  late final _RemuxDart _remux;
  late final _RenderDart _render;
  late final _ReadTagsDart _readTags;
  late final _ReadCoverDart _readCover;
  late final _WriteTagsDart _writeTags;
  late final _RecStartDart _recStart;
  late final _VoidDart _recPause;
  late final _VoidDart _recResume;
  late final _Int64Dart _recStop;
  late final _RecSetGainDart _recSetGain;
  late final _FloatDart _recLevel;
  late final _Int64Dart _recPosition;
  late final _Int32Dart _recIsActive;
  late final _Int32VoidDart _recSetDenoise;
  late final _RecDrainPeaksDart _recDrainPeaks;
  late final _UpdateJsonDart _denoiseAvailable;
  late final _SetProjectDart _setProject;
  late final _VoidDart _clear;
  late final _VoidDart _play;
  late final _VoidDart _pause;
  late final _SeekDart _seek;
  late final _Int64Dart _position;
  late final _Int64Dart _duration;
  late final _Int32Dart _isPlaying;
  late final _Int32Dart _sampleRate;
  late final _SetPlayRangeDart _setPlayRange;
  late final _SetSkipRangeDart _setSkipRange;
  late final _UpdateJsonDart _updateClip;
  late final _UpdateJsonDart _setMasterDsp;
  late final _SetTrackDart _setTrackState;

  void initialize({required String modelDirectory}) {
    final directory = modelDirectory.toNativeUtf8();
    final error = calloc<Pointer<Char>>();
    try {
      _requireSuccess(_initialize(directory.cast<Char>(), error), error);
    } finally {
      malloc.free(directory);
      calloc.free(error);
    }
  }

  /// Returns media metadata. This performs file I/O and should not run on the UI isolate.
  Map<String, Object?> probe(String source) {
    final nativeSource = source.toNativeUtf8();
    final error = calloc<Pointer<Char>>();
    Pointer<Char> result = nullptr;
    try {
      result = _probe(nativeSource.cast<Char>(), error);
      if (result == nullptr) {
        final message = _takeError(error) ?? 'Native media probe failed.';
        _freeErrorPointer(error);
        throw StateError(message);
      }
      final jsonText = result.cast<Utf8>().toDartString();
      return (jsonDecode(jsonText) as Map).cast<String, Object?>();
    } finally {
      if (result != nullptr) _free(result.cast<Void>());
      _freeErrorPointer(error);
      malloc.free(nativeSource);
      calloc.free(error);
    }
  }

  /// Extracts a peak cache. This is synchronous native file I/O; call off the UI isolate.
  int extractPeaks({required String source, required String cachePath, int peaksPerSecond = 100}) {
    final nativeSource = source.toNativeUtf8();
    final nativeCache = cachePath.toNativeUtf8();
    final error = calloc<Pointer<Char>>();
    try {
      final count = _extractPeaks(
        nativeSource.cast<Char>(),
        nativeCache.cast<Char>(),
        peaksPerSecond,
        error,
      );
      if (count < 0) {
        final message = _takeError(error) ?? 'Native peak extraction failed.';
        _freeErrorPointer(error);
        throw StateError(message);
      }
      _freeErrorPointer(error);
      return count;
    } finally {
      malloc.free(nativeSource);
      malloc.free(nativeCache);
      calloc.free(error);
    }
  }

  Map<String, Object?> planRemux(String source) {
    final nativeSource = source.toNativeUtf8();
    final error = calloc<Pointer<Char>>();
    Pointer<Char> result = nullptr;
    try {
      result = _planRemux(nativeSource.cast<Char>(), error);
      if (result == nullptr) {
        final message = _takeError(error) ?? 'Native remux planning failed.';
        _freeErrorPointer(error);
        throw StateError(message);
      }
      return (jsonDecode(result.cast<Utf8>().toDartString()) as Map).cast<String, Object?>();
    } finally {
      if (result != nullptr) _free(result.cast<Void>());
      _freeErrorPointer(error);
      malloc.free(nativeSource);
      calloc.free(error);
    }
  }

  void remux({required String source, required String outputPath, required String muxer}) {
    final nativeSource = source.toNativeUtf8();
    final nativeOutput = outputPath.toNativeUtf8();
    final nativeMuxer = muxer.toNativeUtf8();
    final error = calloc<Pointer<Char>>();
    try {
      _requireSuccess(
        _remux(nativeSource.cast<Char>(), nativeOutput.cast<Char>(), nativeMuxer.cast<Char>(), error),
        error,
      );
    } finally {
      malloc.free(nativeSource);
      malloc.free(nativeOutput);
      malloc.free(nativeMuxer);
      calloc.free(error);
    }
  }

  /// Renders an export synchronously. Run this through a worker isolate in a Flutter application.
  void render({
    required String projectJson,
    required String encoderJson,
    required String outputPath,
    required String tempDirectory,
    int startUs = 0,
    int endUs = 0,
    int renderRate = 48000,
  }) {
    final project = projectJson.toNativeUtf8();
    final encoder = encoderJson.toNativeUtf8();
    final output = outputPath.toNativeUtf8();
    final temp = tempDirectory.toNativeUtf8();
    final error = calloc<Pointer<Char>>();
    try {
      _requireSuccess(
        _render(
          project.cast<Char>(),
          encoder.cast<Char>(),
          output.cast<Char>(),
          startUs,
          endUs,
          renderRate,
          temp.cast<Char>(),
          error,
        ),
        error,
      );
    } finally {
      malloc.free(project);
      malloc.free(encoder);
      malloc.free(output);
      malloc.free(temp);
      calloc.free(error);
    }
  }

  Map<String, Object?> readTags({required String source, required String nameHint}) {
    final nativeSource = source.toNativeUtf8();
    final nativeHint = nameHint.toNativeUtf8();
    final error = calloc<Pointer<Char>>();
    Pointer<Char> result = nullptr;
    try {
      result = _readTags(nativeSource.cast<Char>(), nativeHint.cast<Char>(), error);
      if (result == nullptr) {
        final message = _takeError(error) ?? 'Native tag read failed.';
        _freeErrorPointer(error);
        throw StateError(message);
      }
      return (jsonDecode(result.cast<Utf8>().toDartString()) as Map).cast<String, Object?>();
    } finally {
      if (result != nullptr) _free(result.cast<Void>());
      _freeErrorPointer(error);
      malloc.free(nativeSource);
      malloc.free(nativeHint);
      calloc.free(error);
    }
  }

  Uint8List readCover({required String source, required String nameHint}) {
    final nativeSource = source.toNativeUtf8();
    final nativeHint = nameHint.toNativeUtf8();
    final bytes = calloc<Pointer<Uint8>>();
    final length = calloc<Int64>();
    final error = calloc<Pointer<Char>>();
    try {
      _requireSuccess(
        _readCover(nativeSource.cast<Char>(), nativeHint.cast<Char>(), bytes, length, error),
        error,
      );
      if (length.value == 0 || bytes.value == nullptr) return Uint8List(0);
      return Uint8List.fromList(bytes.value.asTypedList(length.value));
    } finally {
      if (bytes.value != nullptr) _free(bytes.value.cast<Void>());
      _freeErrorPointer(error);
      malloc.free(nativeSource);
      malloc.free(nativeHint);
      calloc.free(bytes);
      calloc.free(length);
      calloc.free(error);
    }
  }

  void writeTags({
    required String path,
    required Map<String, Object?> tags,
    Uint8List? cover,
    String coverMime = '',
    int coverMode = 0,
  }) {
    final nativePath = path.toNativeUtf8();
    final nativeTags = jsonEncode(tags).toNativeUtf8();
    final nativeMime = coverMime.toNativeUtf8();
    final data = cover ?? Uint8List(0);
    final Pointer<Uint8> nativeCover = data.isEmpty ? nullptr : calloc<Uint8>(data.length);
    final error = calloc<Pointer<Char>>();
    try {
      if (data.isNotEmpty) nativeCover.asTypedList(data.length).setAll(0, data);
      _requireSuccess(
        _writeTags(
          nativePath.cast<Char>(),
          nativeTags.cast<Char>(),
          nativeCover,
          data.length,
          nativeMime.cast<Char>(),
          coverMode,
          error,
        ),
        error,
      );
    } finally {
      if (data.isNotEmpty) calloc.free(nativeCover);
      malloc.free(nativePath);
      malloc.free(nativeTags);
      malloc.free(nativeMime);
      _freeErrorPointer(error);
      calloc.free(error);
    }
  }

  void setProjectJson(String projectJson) => _withNativeString(projectJson, (value, error) {
        _requireSuccess(_setProject(value, error), error);
      });

  void updateClipJson(String clipJson) => _withNativeString(clipJson, (value, error) {
        _requireSuccess(_updateClip(value, error), error);
      });

  void setMasterDspJson(String dspJson) => _withNativeString(dspJson, (value, error) {
        _requireSuccess(_setMasterDsp(value, error), error);
      });

  void clear() => _clear();
  void play() => _play();
  void pause() => _pause();
  void seekToUs(int positionUs) => _seek(positionUs);
  int get positionUs => _position();
  int get durationUs => _duration();
  bool get isPlaying => _isPlaying() != 0;
  int get sampleRate => _sampleRate();

  void setPlayRange({required int startUs, required int endUs, bool loop = false}) =>
      _setPlayRange(startUs, endUs, loop ? 1 : 0);

  void setSkipRange({required int startUs, required int endUs}) =>
      _setSkipRange(startUs, endUs);

  void setTrackState({
    required int trackId,
    required double gainDb,
    required bool muted,
    required bool solo,
  }) => _setTrackState(trackId, gainDb, muted ? 1 : 0, solo ? 1 : 0);

  bool startRecording({
    required String path,
    required String encoderJson,
    required int channels,
    bool liveDenoise = false,
  }) {
    final nativePath = path.toNativeUtf8();
    final nativeEncoder = encoderJson.toNativeUtf8();
    final error = calloc<Pointer<Char>>();
    try {
      _requireSuccess(
        _recStart(
          nativePath.cast<Char>(),
          nativeEncoder.cast<Char>(),
          channels,
          liveDenoise ? 1 : 0,
          error,
        ),
        error,
      );
      return true;
    } finally {
      malloc.free(nativePath);
      malloc.free(nativeEncoder);
      calloc.free(error);
    }
  }

  void pauseRecording() => _recPause();
  void resumeRecording() => _recResume();
  void setRecordingGain(double gainDb) => _recSetGain(gainDb);
  void setRecordingDenoise(bool enabled) => _recSetDenoise(enabled ? 1 : 0);
  double get recordingLevel => _recLevel();
  int get recordingPositionUs => _recPosition();
  bool get isRecording => _recIsActive() != 0;

  int stopRecording() {
    final duration = _recStop();
    if (duration < 0) throw StateError('Native recorder failed to finalize the recording.');
    return duration;
  }

  List<double> drainRecordingPeaks() {
    final values = calloc<Pointer<Float>>();
    final count = calloc<Int64>();
    final error = calloc<Pointer<Char>>();
    try {
      _requireSuccess(_recDrainPeaks(values, count, error), error);
      if (count.value == 0 || values.value == nullptr) return const [];
      return List<double>.from(values.value.asTypedList(count.value));
    } finally {
      if (values.value != nullptr) _free(values.value.cast<Void>());
      _freeErrorPointer(error);
      calloc.free(values);
      calloc.free(count);
      calloc.free(error);
    }
  }

  bool denoiseAvailable(String mode) {
    final nativeMode = mode.toNativeUtf8();
    final error = calloc<Pointer<Char>>();
    try {
      final available = _denoiseAvailable(nativeMode.cast<Char>(), error);
      final message = _takeError(error);
      if (message != null) {
        _freeErrorPointer(error);
        throw StateError(message);
      }
      return available != 0;
    } finally {
      malloc.free(nativeMode);
      _freeErrorPointer(error);
      calloc.free(error);
    }
  }

  void _withNativeString(
    String value,
    void Function(Pointer<Char>, Pointer<Pointer<Char>>) call,
  ) {
    final nativeValue = value.toNativeUtf8();
    final error = calloc<Pointer<Char>>();
    try {
      call(nativeValue.cast<Char>(), error);
    } finally {
      malloc.free(nativeValue);
      calloc.free(error);
    }
  }

  void _requireSuccess(int result, Pointer<Pointer<Char>> error) {
    if (result != 0) {
      final message = _takeError(error);
      if (message != null) _freeErrorPointer(error);
      return;
    }
    final message = _takeError(error) ?? 'Native TarangFX operation failed.';
    _freeErrorPointer(error);
    throw StateError(message);
  }

  String? _takeError(Pointer<Pointer<Char>> error) {
    final pointer = error.value;
    if (pointer == nullptr) return null;
    return pointer.cast<Utf8>().toDartString();
  }

  void _freeErrorPointer(Pointer<Pointer<Char>> error) {
    final pointer = error.value;
    if (pointer != nullptr) {
      _free(pointer.cast<Void>());
      error.value = nullptr;
    }
  }
}

typedef _Int32Native = Int32 Function();
typedef _Int32Dart = int Function();
typedef _Int64Native = Int64 Function();
typedef _Int64Dart = int Function();
typedef _VoidNative = Void Function();
typedef _VoidDart = void Function();
typedef _FreeNative = Void Function(Pointer<Void>);
typedef _FreeDart = void Function(Pointer<Void>);
typedef _InitializeNative = Int32 Function(Pointer<Char>, Pointer<Pointer<Char>>);
typedef _InitializeDart = int Function(Pointer<Char>, Pointer<Pointer<Char>>);
typedef _ProbeNative = Pointer<Char> Function(Pointer<Char>, Pointer<Pointer<Char>>);
typedef _ProbeDart = Pointer<Char> Function(Pointer<Char>, Pointer<Pointer<Char>>);
typedef _ExtractPeaksNative = Int32 Function(
  Pointer<Char>,
  Pointer<Char>,
  Int32,
  Pointer<Pointer<Char>>,
);
typedef _ExtractPeaksDart = int Function(
  Pointer<Char>,
  Pointer<Char>,
  int,
  Pointer<Pointer<Char>>,
);
typedef _RemuxNative = Int32 Function(
  Pointer<Char>,
  Pointer<Char>,
  Pointer<Char>,
  Pointer<Pointer<Char>>,
);
typedef _RemuxDart = int Function(
  Pointer<Char>,
  Pointer<Char>,
  Pointer<Char>,
  Pointer<Pointer<Char>>,
);
typedef _RenderNative = Int32 Function(
  Pointer<Char>,
  Pointer<Char>,
  Pointer<Char>,
  Int64,
  Int64,
  Int32,
  Pointer<Char>,
  Pointer<Pointer<Char>>,
);
typedef _RenderDart = int Function(
  Pointer<Char>,
  Pointer<Char>,
  Pointer<Char>,
  int,
  int,
  int,
  Pointer<Char>,
  Pointer<Pointer<Char>>,
);
typedef _ReadTagsNative = Pointer<Char> Function(
  Pointer<Char>,
  Pointer<Char>,
  Pointer<Pointer<Char>>,
);
typedef _ReadTagsDart = Pointer<Char> Function(
  Pointer<Char>,
  Pointer<Char>,
  Pointer<Pointer<Char>>,
);
typedef _ReadCoverNative = Int32 Function(
  Pointer<Char>,
  Pointer<Char>,
  Pointer<Pointer<Uint8>>,
  Pointer<Int64>,
  Pointer<Pointer<Char>>,
);
typedef _ReadCoverDart = int Function(
  Pointer<Char>,
  Pointer<Char>,
  Pointer<Pointer<Uint8>>,
  Pointer<Int64>,
  Pointer<Pointer<Char>>,
);
typedef _WriteTagsNative = Int32 Function(
  Pointer<Char>,
  Pointer<Char>,
  Pointer<Uint8>,
  Int64,
  Pointer<Char>,
  Int32,
  Pointer<Pointer<Char>>,
);
typedef _WriteTagsDart = int Function(
  Pointer<Char>,
  Pointer<Char>,
  Pointer<Uint8>,
  int,
  Pointer<Char>,
  int,
  Pointer<Pointer<Char>>,
);
typedef _RecStartNative = Int32 Function(
  Pointer<Char>,
  Pointer<Char>,
  Int32,
  Int32,
  Pointer<Pointer<Char>>,
);
typedef _RecStartDart = int Function(
  Pointer<Char>,
  Pointer<Char>,
  int,
  int,
  Pointer<Pointer<Char>>,
);
typedef _RecSetGainNative = Void Function(Float);
typedef _RecSetGainDart = void Function(double);
typedef _FloatNative = Float Function();
typedef _FloatDart = double Function();
typedef _Int32VoidNative = Void Function(Int32);
typedef _Int32VoidDart = void Function(int);
typedef _RecDrainPeaksNative = Int32 Function(
  Pointer<Pointer<Float>>,
  Pointer<Int64>,
  Pointer<Pointer<Char>>,
);
typedef _RecDrainPeaksDart = int Function(
  Pointer<Pointer<Float>>,
  Pointer<Int64>,
  Pointer<Pointer<Char>>,
);
typedef _SetProjectNative = Int32 Function(Pointer<Char>, Pointer<Pointer<Char>>);
typedef _SetProjectDart = int Function(Pointer<Char>, Pointer<Pointer<Char>>);
typedef _UpdateJsonNative = Int32 Function(Pointer<Char>, Pointer<Pointer<Char>>);
typedef _UpdateJsonDart = int Function(Pointer<Char>, Pointer<Pointer<Char>>);
typedef _SeekNative = Void Function(Int64);
typedef _SeekDart = void Function(int);
typedef _SetPlayRangeNative = Void Function(Int64, Int64, Int32);
typedef _SetPlayRangeDart = void Function(int, int, int);
typedef _SetSkipRangeNative = Void Function(Int64, Int64);
typedef _SetSkipRangeDart = void Function(int, int);
typedef _SetTrackNative = Void Function(Int64, Float, Int32, Int32);
typedef _SetTrackDart = void Function(int, double, int, int);
