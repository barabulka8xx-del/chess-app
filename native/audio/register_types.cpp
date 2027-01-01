#include "register_types.h"
#include "phonk_synth.h"
#include <godot_cpp/core/class_db.hpp>
using namespace godot;
void initialize_chessfunk(ModuleInitializationLevel level) { if (level != MODULE_INITIALIZATION_LEVEL_SCENE) return; ClassDB::register_class<PhonkSynth>(); }
void uninitialize_chessfunk(ModuleInitializationLevel level) { if (level != MODULE_INITIALIZATION_LEVEL_SCENE) return; }
