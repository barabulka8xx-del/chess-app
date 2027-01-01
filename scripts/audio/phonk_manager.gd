extends Node
const TRACKS := ["Lua na Praça", "Направление", "Uranium", "Perigosa", "Rebola", "Райя", "Зора", "Mysterious Game"]
const TEMPO := 120
var current_track := 0
var player: AudioStreamPlayer
var preview_player: AudioStreamPlayer
var native_synth: Object

func _ready() -> void:
	var extension_path := "res://native/audio/chessfunk_audio.gdextension"
	if ResourceLoader.exists(extension_path) and not GDExtensionManager.is_extension_loaded(extension_path):
		GDExtensionManager.load_extension(extension_path)
	player = AudioStreamPlayer.new()
	add_child(player)
	preview_player = AudioStreamPlayer.new()
	add_child(preview_player)
	player.finished.connect(_on_track_finished)
	if ClassDB.class_exists("PhonkSynth"):
		native_synth = ClassDB.instantiate("PhonkSynth")

func play_track(index: int) -> void:
	current_track = posmod(index, TRACKS.size())
	player.stream = _make_stream(current_track, 8.0, false)
	player.play()

func _on_track_finished() -> void:
	if is_inside_tree():
		player.stream = _make_stream(current_track, 8.0, false)
		player.play()

func play_drop(index: int) -> void:
	preview_player.stop()
	preview_player.stream = _make_stream(index, 1.25, true)
	preview_player.play()

func preview(index: int) -> void:
	preview_player.stop()
	preview_player.stream = _make_stream(index, 4.0, false)
	preview_player.play()

func _make_stream(index: int, seconds: float, drop_only: bool) -> AudioStreamWAV:
	if native_synth != null and is_instance_valid(native_synth):
		var generated = native_synth.call("generate", posmod(index, TRACKS.size()), seconds, drop_only)
		if generated is AudioStreamWAV:
			return generated
	return synthesize(index, seconds, drop_only)

func synthesize(index: int, seconds: float, drop_only := false) -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate * seconds)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9281 + index * 171
	var base: float = [48.0,42.0,39.0,52.0,46.0,44.0,36.0,50.0][posmod(index,8)]
	for i in range(count):
		var t := float(i) / float(rate)
		var beat := fposmod(t * 2.0, 1.0)
		var bar := fposmod(t * 0.5, 1.0)
		var kick_env := exp(-beat * 20.0) if beat < 0.48 else 0.0
		var kick_freq := 48.0 - 22.0 * minf(1.0, beat * 3.0)
		var kick := sin(TAU * kick_freq * t) * kick_env
		var bass_env := 0.0 if beat > 0.72 else 0.75 + 0.25 * sin(TAU * 3.0 * t)
		var raw_bass := sin(TAU * (base + float(index % 3) * 3.0) * t)
		var bass := tanh(raw_bass * 3.2) * bass_env * 0.34
		var cow_env := exp(-beat * 25.0) if beat < 0.10 else 0.0
		var cow := (sin(TAU * (720.0 + float(index) * 39.0) * t) + sin(TAU * (1080.0 + float(index) * 17.0) * t) * 0.45) * cow_env
		var hat_env := exp(-fposmod(t * 8.0,1.0) * 34.0)
		var hat := (rng.randf() * 2.0 - 1.0) * hat_env * (0.08 if index%2==0 else 0.045)
		var accent := sin(TAU * (base*2.0) * t) * (0.05 if bar < 0.04 else 0.0)
		var sample := clampf((kick*0.72 + bass + cow*0.16 + hat + accent) * (0.72 if drop_only else 0.52),-1.0,1.0)
		bytes.encode_s16(i*2,int(sample*32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = bytes
	return stream
