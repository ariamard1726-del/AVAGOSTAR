#pragma once

#include <stdint.h>

#if defined(__GNUC__)
#define TFX_FFI_EXPORT __attribute__((visibility("default")))
#else
#define TFX_FFI_EXPORT
#endif

#ifdef __cplusplus
extern "C" {
#endif

// Versioned, stable C ABI for Dart FFI. Every returned char* is owned by the caller and must be
// released with tfx_ffi_free(). Error output pointers may be null.
TFX_FFI_EXPORT int32_t tfx_ffi_api_version(void);
TFX_FFI_EXPORT void tfx_ffi_free(void* allocation);
TFX_FFI_EXPORT int32_t tfx_ffi_initialize(const char* model_directory, char** error_message);
TFX_FFI_EXPORT char* tfx_ffi_probe_json(const char* source, char** error_message);

// Real-time playback engine. Time values use microseconds, matching the native engine API.
TFX_FFI_EXPORT int32_t tfx_ffi_engine_set_project(const char* project_json, char** error_message);
TFX_FFI_EXPORT void tfx_ffi_engine_clear(void);
TFX_FFI_EXPORT void tfx_ffi_engine_play(void);
TFX_FFI_EXPORT void tfx_ffi_engine_pause(void);
TFX_FFI_EXPORT void tfx_ffi_engine_seek_us(int64_t position_us);
TFX_FFI_EXPORT int64_t tfx_ffi_engine_position_us(void);
TFX_FFI_EXPORT int64_t tfx_ffi_engine_duration_us(void);
TFX_FFI_EXPORT int32_t tfx_ffi_engine_is_playing(void);
TFX_FFI_EXPORT int32_t tfx_ffi_engine_sample_rate(void);
TFX_FFI_EXPORT void tfx_ffi_engine_set_play_range(int64_t start_us, int64_t end_us, int32_t loop);
TFX_FFI_EXPORT void tfx_ffi_engine_set_skip_range(int64_t start_us, int64_t end_us);
TFX_FFI_EXPORT int32_t tfx_ffi_engine_update_clip(const char* clip_json, char** error_message);
TFX_FFI_EXPORT int32_t tfx_ffi_engine_set_master_dsp(const char* dsp_json, char** error_message);
TFX_FFI_EXPORT void tfx_ffi_engine_set_track_state(int64_t track_id, float gain_db, int32_t muted, int32_t solo);

#ifdef __cplusplus
}
#endif
