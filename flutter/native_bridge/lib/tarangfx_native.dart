import 'dart:convert';
import 'dart:ffi';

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
