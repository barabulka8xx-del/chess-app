# Native PhonkSynth GDExtension

The game is fully playable without this library. `scripts/audio/phonk_manager.gd`
checks whether `PhonkSynth` is registered and otherwise uses its built-in
GDScript synthesizer.

## Build requirements

- Godot 4.3 Standard and matching 4.3 export templates.
- CMake 3.20+, Ninja or Make, and a C++17 compiler.
- The Godot C++ bindings matching the engine version.

From the repository root, fetch the matching bindings:

```sh
git clone --depth 1 --branch godot-4.3-stable https://github.com/godotengine/godot-cpp.git native/audio/godot-cpp
```

### Linux desktop

```sh
cmake -S native/audio -B native/audio/build-linux -DCMAKE_BUILD_TYPE=Release
cmake --build native/audio/build-linux --config Release -j2
mkdir -p native/audio/bin/linux
cp native/audio/build-linux/libchessfunk_audio.so native/audio/bin/linux/
```

### Android ARM64

Install Android SDK and NDK (NDK r25c or a version supported by your Godot 4.3 toolchain), then set `ANDROID_NDK_HOME`.

```sh
cmake -S native/audio -B native/audio/build-android \
  -DCMAKE_TOOLCHAIN_FILE="$ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI=arm64-v8a \
  -DANDROID_PLATFORM=android-24 \
  -DCMAKE_BUILD_TYPE=Release
cmake --build native/audio/build-android --config Release -j2
mkdir -p native/audio/bin/android
cp native/audio/build-android/libchessfunk_audio.so native/audio/bin/android/
```

The extension descriptor is `native/audio/chessfunk_audio.gdextension`.
It maps Linux x86_64 and Android ARM64 libraries. Build the native library for
the target platform before exporting if you want native audio. Do not commit
build directories or the cloned `godot-cpp` checkout.

## Audio API

`PhonkSynth.generate(track: int, seconds: float, drop_only: bool) -> AudioStreamWAV`

Eight deterministic 120 BPM procedural patterns are generated from kick,
saturated 808-style bass, cowbell and hi-hat layers. The GDScript fallback
provides the same eight presets and remains active if the extension is absent.
