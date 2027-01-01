#pragma once
#include <godot_cpp/variant/packed_byte_array.hpp>
#include <godot_cpp/classes/ref.hpp>
#include <godot_cpp/classes/audio_stream_wav.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/core/class_db.hpp>
namespace godot {
class PhonkSynth : public RefCounted {
	GDCLASS(PhonkSynth, RefCounted)
protected:
	static void _bind_methods();
public:
	Ref<AudioStreamWav> generate(int track, double seconds, bool drop_only = false) const;
};
}
