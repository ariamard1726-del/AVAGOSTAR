#include "ffi/TarangFxFfi.h"

#include <cstdlib>
#include <cstring>
#include <exception>
#include <string>

#include <json.hpp>

#include "ai/StreamDenoiser.h"
#include "engine/AudioEngine.h"
#include "io/FfmpegDecoder.h"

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

}  // extern "C"
