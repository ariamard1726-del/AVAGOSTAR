#include "ffi/TarangFxFfi.h"

#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <exception>
#include <limits>
#include <string>
#include <vector>

#include <json.hpp>

#include "ai/StreamDenoiser.h"
#include "engine/AudioEngine.h"
#include "engine/OfflineRenderer.h"
#include "engine/Recorder.h"
#include "engine/WaveformExtractor.h"
#include "io/FfmpegDecoder.h"
#include "io/FfmpegEncoder.h"
#include "io/TagLibBridge.h"

using nlohmann::json;
using namespace tfx;

namespace {

void resetError(char** error) noexcept {
    if (error) *error = nullptr;
}

void setError(char** out, const char* message) noexcept {
    if (!out) return;
    *out = nullptr;
    if (!message) return;
    const size_t size = std::strlen(message) + 1;
    auto* copy = static_cast<char*>(std::malloc(size));
    if (copy) std::memcpy(copy, message, size);
    *out = copy;
}

void setError(char** out, const std::string& message) noexcept {
    setError(out, message.c_str());
}

char* copyString(const std::string& value) noexcept {
    const size_t size = value.size() + 1;
    auto* copy = static_cast<char*>(std::malloc(size));
    if (copy) std::memcpy(copy, value.c_str(), size);
    return copy;
}

bool requireString(const char* value, const char* name, char** error) {
    if (value) return true;
    setError(error, std::string(name) + " must not be null");
    return false;
}

}  // namespace

extern "C" {

int32_t tfx_ffi_api_version(void) { return 1; }

void tfx_ffi_free(void* allocation) { std::free(allocation); }

int32_t tfx_ffi_initialize(const char* modelDirectory, char** error) {
    resetError(error);
    try {
        if (!requireString(modelDirectory, "model_directory", error)) return 0;
        setDenoiserModelDirectory(modelDirectory);
        return 1;
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown native initialization error");
    }
    return 0;
}

char* tfx_ffi_probe_json(const char* source, char** error) {
    resetError(error);
    try {
        if (!requireString(source, "source", error)) return nullptr;
        MediaInfo info;
        if (!FfmpegDecoder::probe(source, info)) {
            setError(error, "unable to probe audio source");
            return nullptr;
        }
        const json result = {{"durationUs", info.durationUs}, {"sampleRate", info.sampleRate},
                             {"channels", info.channels}, {"bitRate", info.bitRate},
                             {"codec", info.codec}, {"container", info.container},
                             {"hasAudio", info.hasAudio}, {"hasVideo", info.hasVideo},
                             {"bitsPerSample", info.bitsPerSample}};
        return copyString(result.dump());
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown media probe error");
    }
    return nullptr;
}

int32_t tfx_ffi_extract_peaks(const char* source, const char* cachePath,
                              int32_t peaksPerSecond, char** error) {
    resetError(error);
    try {
        if (!requireString(source, "source", error) || !requireString(cachePath, "cache_path", error)) return -1;
        if (peaksPerSecond <= 0 || peaksPerSecond > 10000) {
            setError(error, "peaks_per_second must be in the range 1..10000");
            return -1;
        }
        const int result = extractPeaks(source, cachePath, peaksPerSecond, {});
        if (result < 0) setError(error, result == -2 ? "peak extraction cancelled" : "peak extraction failed");
        return result;
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown waveform extraction error");
    }
    return -1;
}

char* tfx_ffi_plan_remux_json(const char* source, char** error) {
    resetError(error);
    try {
        if (!requireString(source, "source", error)) return nullptr;
        const RemuxPlan plan = planAudioRemux(source);
        const json result = {{"codec", plan.codec}, {"muxer", plan.muxer}, {"extension", plan.extension}};
        return copyString(result.dump());
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown remux planning error");
    }
    return nullptr;
}

int32_t tfx_ffi_remux(const char* source, const char* outputPath, const char* muxer, char** error) {
    resetError(error);
    try {
        if (!requireString(source, "source", error) || !requireString(outputPath, "output_path", error) ||
            !requireString(muxer, "muxer", error)) return 0;
        std::string detail;
        if (remuxAudio(source, outputPath, muxer, {}, detail)) return 1;
        setError(error, detail.empty() ? "remux failed" : detail);
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown remux error");
    }
    return 0;
}

int32_t tfx_ffi_render(const char* projectJson, const char* encoderJson, const char* outputPath,
                       int64_t startUs, int64_t endUs, int32_t renderRate,
                       const char* tempDirectory, char** error) {
    resetError(error);
    try {
        if (!requireString(projectJson, "project_json", error) ||
            !requireString(encoderJson, "encoder_json", error) ||
            !requireString(outputPath, "output_path", error) ||
            !requireString(tempDirectory, "temp_directory", error)) return 0;
        RenderRequest request;
        std::string detail;
        if (!parseProject(projectJson, request.project, detail)) {
            setError(error, "invalid project: " + detail);
            return 0;
        }
        if (!parseEncoderConfig(encoderJson, request.encoder, detail)) {
            setError(error, "invalid encoder config: " + detail);
            return 0;
        }
        request.outPath = outputPath;
        request.tempDir = tempDirectory;
        request.startUs = startUs;
        request.endUs = endUs;
        request.renderRate = renderRate > 0 ? renderRate : 48000;
        if (renderProject(request, {}, detail)) return 1;
        setError(error, detail.empty() ? "render failed" : detail);
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown offline render error");
    }
    return 0;
}

int32_t tfx_ffi_engine_set_project(const char* projectJson, char** error) {
    resetError(error);
    try {
        if (!requireString(projectJson, "project_json", error)) return 0;
        std::string detail;
        if (AudioEngine::instance().setProject(projectJson, detail)) return 1;
        setError(error, detail.empty() ? "invalid project" : detail);
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown project load error");
    }
    return 0;
}

void tfx_ffi_engine_clear(void) {
    try { AudioEngine::instance().clearProject(); } catch (...) {}
}

void tfx_ffi_engine_play(void) {
    try { AudioEngine::instance().play(); } catch (...) {}
}

void tfx_ffi_engine_pause(void) {
    try { AudioEngine::instance().pause(); } catch (...) {}
}

void tfx_ffi_engine_seek_us(int64_t positionUs) {
    try { AudioEngine::instance().seekUs(positionUs); } catch (...) {}
}

int64_t tfx_ffi_engine_position_us(void) {
    try { return AudioEngine::instance().positionUs(); } catch (...) { return 0; }
}

int64_t tfx_ffi_engine_duration_us(void) {
    try { return AudioEngine::instance().durationUs(); } catch (...) { return 0; }
}

int32_t tfx_ffi_engine_is_playing(void) {
    try { return AudioEngine::instance().isPlaying() ? 1 : 0; } catch (...) { return 0; }
}

int32_t tfx_ffi_engine_sample_rate(void) {
    try { return AudioEngine::instance().sampleRate(); } catch (...) { return 0; }
}

void tfx_ffi_engine_set_play_range(int64_t startUs, int64_t endUs, int32_t loop) {
    try { AudioEngine::instance().setPlayRange(startUs, endUs, loop != 0); } catch (...) {}
}

void tfx_ffi_engine_set_skip_range(int64_t startUs, int64_t endUs) {
    try { AudioEngine::instance().setSkipRange(startUs, endUs); } catch (...) {}
}

int32_t tfx_ffi_engine_update_clip(const char* clipJson, char** error) {
    resetError(error);
    try {
        if (!requireString(clipJson, "clip_json", error)) return 0;
        if (AudioEngine::instance().updateClip(clipJson)) return 1;
        setError(error, "native engine rejected clip update");
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown clip update error");
    }
    return 0;
}

int32_t tfx_ffi_engine_set_master_dsp(const char* dspJson, char** error) {
    resetError(error);
    try {
        if (!requireString(dspJson, "dsp_json", error)) return 0;
        if (AudioEngine::instance().setMasterDsp(dspJson)) return 1;
        setError(error, "native engine rejected master DSP settings");
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown master DSP update error");
    }
    return 0;
}

void tfx_ffi_engine_set_track_state(int64_t trackId, float gainDb, int32_t muted, int32_t solo) {
    try { AudioEngine::instance().setTrackState(trackId, gainDb, muted != 0, solo != 0); } catch (...) {}
}

char* tfx_ffi_read_tags_json(const char* source, const char* nameHint, char** error) {
    resetError(error);
    try {
        if (!requireString(source, "source", error) || !requireString(nameHint, "name_hint", error)) return nullptr;
        AudioTags tags;
        if (!readTags(source, nameHint, tags)) {
            setError(error, "unable to read audio tags");
            return nullptr;
        }
        const json result = {{"title", tags.title}, {"artist", tags.artist}, {"album", tags.album},
                             {"albumArtist", tags.albumArtist}, {"year", tags.year},
                             {"trackNumber", tags.track}, {"genre", tags.genre},
                             {"comment", tags.comment}, {"hasCover", !tags.cover.empty()},
                             {"coverMime", tags.coverMime}};
        return copyString(result.dump());
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown tag read error");
    }
    return nullptr;
}

int32_t tfx_ffi_read_cover(const char* source, const char* nameHint, uint8_t** bytes,
                           int64_t* length, char** error) {
    resetError(error);
    if (bytes) *bytes = nullptr;
    if (length) *length = 0;
    try {
        if (!bytes || !length) {
            setError(error, "cover output pointers must not be null");
            return 0;
        }
        if (!requireString(source, "source", error) || !requireString(nameHint, "name_hint", error)) return 0;
        AudioTags tags;
        if (!readTags(source, nameHint, tags)) {
            setError(error, "unable to read cover art");
            return 0;
        }
        if (tags.cover.empty()) return 1;
        auto* copy = static_cast<uint8_t*>(std::malloc(tags.cover.size()));
        if (!copy) {
            setError(error, "out of memory copying cover art");
            return 0;
        }
        std::memcpy(copy, tags.cover.data(), tags.cover.size());
        *bytes = copy;
        *length = static_cast<int64_t>(tags.cover.size());
        return 1;
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown cover read error");
    }
    return 0;
}

int32_t tfx_ffi_write_tags(const char* path, const char* tagsJson, const uint8_t* cover,
                           int64_t coverLength, const char* coverMime, int32_t coverMode,
                           char** error) {
    resetError(error);
    try {
        if (!requireString(path, "path", error) || !requireString(tagsJson, "tags_json", error) ||
            !requireString(coverMime, "cover_mime", error)) return 0;
        if (coverLength < 0 || coverLength > 32LL * 1024 * 1024 || (coverLength > 0 && !cover)) {
            setError(error, "invalid cover buffer");
            return 0;
        }
        if (coverMode < 0 || coverMode > 2) {
            setError(error, "cover_mode must be 0, 1 or 2");
            return 0;
        }
        AudioTags tags;
        const json fields = json::parse(tagsJson);
        if (!fields.is_object()) {
            setError(error, "tags_json must be an object");
            return 0;
        }
        tags.title = fields.value("title", "");
        tags.artist = fields.value("artist", "");
        tags.album = fields.value("album", "");
        tags.albumArtist = fields.value("albumArtist", "");
        tags.genre = fields.value("genre", "");
        tags.comment = fields.value("comment", "");
        tags.year = fields.value("year", 0);
        tags.track = fields.value("trackNumber", 0);
        if (coverLength > 0) {
            tags.cover.assign(cover, cover + coverLength);
            tags.coverMime = coverMime;
        }
        std::string detail;
        if (writeTags(path, tags, coverMode, detail)) return 1;
        setError(error, detail.empty() ? "tag write failed" : detail);
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown tag write error");
    }
    return 0;
}

int32_t tfx_ffi_rec_start(const char* path, const char* encoderJson, int32_t channels,
                          int32_t liveDenoise, char** error) {
    resetError(error);
    try {
        if (!requireString(path, "path", error) || !requireString(encoderJson, "encoder_json", error)) return 0;
        EncoderConfig config;
        std::string detail;
        if (!parseEncoderConfig(encoderJson, config, detail)) {
            setError(error, detail.empty() ? "invalid encoder config" : detail);
            return 0;
        }
        if (Recorder::instance().start(path, config, channels, liveDenoise != 0, detail)) return 1;
        setError(error, detail.empty() ? "recorder failed to start" : detail);
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown recorder start error");
    }
    return 0;
}

void tfx_ffi_rec_pause(void) { try { Recorder::instance().pause(); } catch (...) {} }
void tfx_ffi_rec_resume(void) { try { Recorder::instance().resume(); } catch (...) {} }
int64_t tfx_ffi_rec_stop(void) { try { return Recorder::instance().stop(); } catch (...) { return -1; } }
void tfx_ffi_rec_set_gain(float gainDb) { try { Recorder::instance().setGainDb(gainDb); } catch (...) {} }
float tfx_ffi_rec_level(void) { try { return Recorder::instance().level(); } catch (...) { return 0.f; } }
int64_t tfx_ffi_rec_position_us(void) { try { return Recorder::instance().recordedUs(); } catch (...) { return 0; } }
int32_t tfx_ffi_rec_is_active(void) { try { return Recorder::instance().isActive() ? 1 : 0; } catch (...) { return 0; } }
void tfx_ffi_rec_set_live_denoise(int32_t enabled) {
    try { Recorder::instance().setLiveDenoise(enabled != 0); } catch (...) {}
}

int32_t tfx_ffi_rec_drain_peaks(float** values, int64_t* count, char** error) {
    resetError(error);
    if (values) *values = nullptr;
    if (count) *count = 0;
    try {
        if (!values || !count) {
            setError(error, "peak output pointers must not be null");
            return 0;
        }
        const std::vector<float> peaks = Recorder::instance().drainPeaks();
        if (peaks.empty()) return 1;
        if (peaks.size() > static_cast<size_t>(std::numeric_limits<int64_t>::max())) {
            setError(error, "too many recorder peaks");
            return 0;
        }
        auto* copy = static_cast<float*>(std::malloc(peaks.size() * sizeof(float)));
        if (!copy) {
            setError(error, "out of memory copying recorder peaks");
            return 0;
        }
        std::memcpy(copy, peaks.data(), peaks.size() * sizeof(float));
        *values = copy;
        *count = static_cast<int64_t>(peaks.size());
        return 1;
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown recorder peak error");
    }
    return 0;
}

int32_t tfx_ffi_denoise_available(const char* mode, char** error) {
    resetError(error);
    try {
        if (!requireString(mode, "mode", error)) return 0;
        return isDenoiserAvailable(mode) ? 1 : 0;
    } catch (const std::exception& e) {
        setError(error, e.what());
    } catch (...) {
        setError(error, "unknown denoiser availability error");
    }
    return 0;
}

}  // extern "C"
