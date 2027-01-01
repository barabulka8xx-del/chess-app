#include "phonk_synth.h"
#include <algorithm>
#include <cmath>
#include <cstdint>
using namespace godot;

void PhonkSynth::_bind_methods() {
	ClassDB::bind_method(D_METHOD("generate", "track", "seconds", "drop_only"), &PhonkSynth::generate, DEFVAL(false));
}

Ref<AudioStreamWAV> PhonkSynth::generate(int track, double seconds, bool drop_only) const {
	const int rate = 22050;
	const int safe_track = ((track % 8) + 8) % 8;
	const double duration = std::clamp(seconds, 0.1, 20.0);
	const int count = static_cast<int>(rate * duration);
	const double bass_notes[8] = {48.0, 42.0, 39.0, 52.0, 46.0, 44.0, 36.0, 50.0};
	PackedByteArray data;
	data.resize(count * 2);
	uint32_t noise_state = 0x9e3779b9u ^ static_cast<uint32_t>(safe_track * 7919);
	for (int i = 0; i < count; ++i) {
		const double t = static_cast<double>(i) / rate;
		const double beat = std::fmod(t * 2.0, 1.0);
		const double bar = std::fmod(t * 0.5, 1.0);
		const double kick_env = beat < 0.48 ? std::exp(-beat * 20.0) : 0.0;
		const double kick_freq = 48.0 - 22.0 * std::min(1.0, beat * 3.0);
		const double kick = std::sin(6.28318530718 * kick_freq * t) * kick_env;
		const double bass_env = beat > 0.72 ? 0.0 : 0.75 + 0.25 * std::sin(6.28318530718 * 3.0 * t);
		const double bass_raw = std::sin(6.28318530718 * bass_notes[safe_track] * t);
		const double bass = std::tanh(bass_raw * 3.2) * bass_env * 0.34;
		const double cow_env = beat < 0.10 ? std::exp(-beat * 25.0) : 0.0;
		const double cow = (std::sin(6.28318530718 * (720.0 + safe_track * 39.0) * t)
			+ std::sin(6.28318530718 * (1080.0 + safe_track * 17.0) * t) * 0.45) * cow_env;
		noise_state ^= noise_state << 13;
		noise_state ^= noise_state >> 17;
		noise_state ^= noise_state << 5;
		const double noise = (static_cast<double>(noise_state & 0xffffu) / 32767.5 - 1.0);
		const double hat_env = std::exp(-std::fmod(t * 8.0, 1.0) * 34.0);
		const double hat = noise * hat_env * (safe_track % 2 == 0 ? 0.08 : 0.045);
		const double accent = std::sin(6.28318530718 * bass_notes[safe_track] * 2.0 * t) * (bar < 0.04 ? 0.05 : 0.0);
		const double gain = drop_only ? 0.72 : 0.52;
		const double sample = std::clamp((kick * 0.72 + bass + cow * 0.16 + hat + accent) * gain, -1.0, 1.0);
		const int16_t value = static_cast<int16_t>(sample * 32767.0);
		data.set(i * 2, static_cast<uint8_t>(value & 0xff));
		data.set(i * 2 + 1, static_cast<uint8_t>((static_cast<uint16_t>(value) >> 8) & 0xff));
	}
	Ref<AudioStreamWAV> wav;
	wav.instantiate();
	wav->set_format(AudioStreamWAV::FORMAT_16_BITS);
	wav->set_mix_rate(rate);
	wav->set_stereo(false);
	wav->set_data(data);
	return wav;
}
