extends Node
const TRACKS := ["Lua na Praça", "Направление", "Uranium", "Perigosa", "Rebola", "Райя", "Зора", "Mysterious Game"]
var current_track := 0
var player: AudioStreamPlayer
var preview_player: AudioStreamPlayer

func _ready() -> void:
	player = AudioStreamPlayer.new()
	add_child(player)
	preview_player = AudioStreamPlayer.new()
	add_child(preview_player)

func play_track(index: int) -> void:
	current_track = posmod(index, TRACKS.size())
	player.stream = synthesize(current_track, 8.0)
	player.play()

func play_drop(index: int) -> void:
	preview_player.stream = synthesize(index, 1.25, true)
	preview_player.play()

func preview(index: int) -> void:
	preview_player.stream = synthesize(index, 4.0)
	preview_player.play()

func synthesize(index: int, seconds: float, drop_only := false) -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate * seconds)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9281 + index * 171
	for i in range(count):
		var t := float(i) / rate
		var beat := fposmod(t * 2.0, 1.0)
		var env := exp(-beat * 20.0) if beat < 0.45 else 0.0
		var kick := sin(TAU * (48.0 - 20.0 * minf(1.0, beat * 3.0)) * t) * env
		var bass := sin(TAU * (42.0 + index * 4.0) * t) * (0.0 if beat > 0.72 else 0.28)
		var cowbell := sin(TAU * (740.0 + index * 37.0) * t) * (0.12 if beat < 0.08 else 0.0)
		var noise := (rng.randf() * 2.0 - 1.0) * 0.02
		var sample := clampf((kick * 0.65 + bass + cowbell + noise) * (0.7 if drop_only else 0.5), -1.0, 1.0)
		bytes.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = bytes
	return stream
