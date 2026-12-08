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
TFX_FFI_EXPORT int32_t tfx_ffi_extract_peaks(const char* source, const char* cache_path,
                                              int32_t peaks_per_second, char** error_message);
TFX_FFI_EXPORT char* tfx_ffi_plan_remux_json(const char* source, char** error_message);
TFX_FFI_EXPORT int32_t tfx_ffi_remux(const char* source, const char* output_path, const char* muxer,
                                      char** error_message);

// Offline project render. This is a blocking call; invoke from a worker isolate/thread.
TFX_FFI_EXPORT int32_t tfx_ffi_render(const char* project_json, const char* encoder_json,
                                       const char* output_path, int64_t start_us, int64_t end_us,
                                       int32_t render_rate, const char* temp_directory,
                                       char** error_message);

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

// Metadata and cover art. Returned buffers are malloc-owned and must be freed with tfx_ffi_free().
TFX_FFI_EXPORT char* tfx_ffi_read_tags_json(const char* source, const char* name_hint,
                                            char** error_message);
TFX_FFI_EXPORT int32_t tfx_ffi_read_cover(const char* source, const char* name_hint,
                                           uint8_t** bytes, int64_t* length,
                                           char** error_message);
TFX_FFI_EXPORT int32_t tfx_ffi_write_tags(const char* path, const char* tags_json,
                                           const uint8_t* cover, int64_t cover_length,
                                           const char* cover_mime, int32_t cover_mode,
                                           char** error_message);

// Recorder. File/encoder operations are blocking where noted; invoke them away from the UI isolate.
TFX_FFI_EXPORT int32_t tfx_ffi_rec_start(const char* path, const char* encoder_json,
                                          int32_t channels, int32_t live_denoise,
                                          char** error_message);
TFX_FFI_EXPORT void tfx_ffi_rec_pause(void);
TFX_FFI_EXPORT void tfx_ffi_rec_resume(void);
TFX_FFI_EXPORT int64_t tfx_ffi_rec_stop(void);
TFX_FFI_EXPORT void tfx_ffi_rec_set_gain(float gain_db);
TFX_FFI_EXPORT float tfx_ffi_rec_level(void);
TFX_FFI_EXPORT int64_t tfx_ffi_rec_position_us(void);
TFX_FFI_EXPORT int32_t tfx_ffi_rec_is_active(void);
TFX_FFI_EXPORT void tfx_ffi_rec_set_live_denoise(int32_t enabled);
TFX_FFI_EXPORT int32_t tfx_ffi_rec_drain_peaks(float** values, int64_t* count,
                                                char** error_message);
TFX_FFI_EXPORT int32_t tfx_ffi_denoise_available(const char* mode, char** error_message);

#ifdef __cplusplus
}
#endif
