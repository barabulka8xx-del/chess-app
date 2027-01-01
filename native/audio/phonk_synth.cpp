#include "phonk_synth.h"
#include <cmath>
using namespace godot;
void PhonkSynth::_bind_methods() {
	ClassDB::bind_method(D_METHOD("generate", "track", "seconds", "drop_only"), &PhonkSynth::generate, DEFVAL(false));
}
Ref<AudioStreamWav> PhonkSynth::generate(int track, double seconds, bool drop_only) const {
	const int rate = 22050;
	const int count = static_cast<int>(rate * seconds);
	PackedByteArray data;
	data.resize(count * 2);
	for (int i = 0; i < count; ++i) {
		double t = static_cast<double>(i) / rate;
		double beat = std::fmod(t * 2.0, 1.0);
		double env = beat < 0.45 ? std::exp(-beat * 20.0) : 0.0;
		double kick = std::sin(6.28318530718 * (48.0 - 20.0 * std::min(1.0, beat * 3.0)) * t) * env;
		double bass = std::sin(6.28318530718 * (42.0 + track * 4.0) * t) * (beat > 0.72 ? 0.0 : 0.28);
		double cow = std::sin(6.28318530718 * (740.0 + track * 37.0) * t) * (beat < 0.08 ? 0.12 : 0.0);
		double sample = std::clamp((kick * 0.65 + bass + cow) * (drop_only ? 0.7 : 0.5), -1.0, 1.0);
		int16_t value = static_cast<int16_t>(sample * 32767.0);
		data.set(i * 2, static_cast<uint8_t>(value & 0xff));
		data.set(i * 2 + 1, static_cast<uint8_t>((value >> 8) & 0xff));
	}
	Ref<AudioStreamWav> wav;
	wav.instantiate();
	wav->set_format(AudioStreamWav::FORMAT_16_BITS);
	wav->set_mix_rate(rate);
	wav->set_stereo(false);
	wav->set_data(data);
	return wav;
}
