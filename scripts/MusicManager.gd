extends Node

var player: AudioStreamPlayer
var menu_music = preload("res://assets/audio/menu_music.ogg")
var game_music = preload("res://assets/audio/game_music.ogg")

func _ready():
	player = AudioStreamPlayer.new()
	player.volume_db = -8.0
	add_child(player)

func play_menu_music():
	if player.stream == menu_music and player.playing:
		return
	player.stream = menu_music
	player.play()

func play_game_music():
	if player.stream == game_music and player.playing:
		return
	player.stream = game_music
	player.play()

func play_sfx(type: String):
	var sfx = AudioStreamPlayer.new()
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = 22050
	gen.buffer_length = 0.25
	sfx.stream = gen
	sfx.volume_db = -6.0
	add_child(sfx)
	sfx.play()
	
	var playback = sfx.get_stream_playback() as AudioStreamGeneratorPlayback
	var frames = int(gen.mix_rate * 0.18)
	var phase = 0.0
	
	for i in range(frames):
		var t = float(i) / frames
		var freq = 220.0
		var sample = 0.0
		match type:
			"flap":
				freq = lerp(160.0, 320.0, t)
				sample = sin(phase * TAU) * (1.0 - t) * 0.4
			"coin":
				freq = 980.0 if t < 0.4 else 1320.0
				sample = sign(sin(phase * TAU)) * (1.0 - t) * 0.25
			"wind":
				freq = lerp(300.0, 680.0, t)
				sample = sin(phase * TAU) * sin(t * PI) * 0.45
			"crash":
				freq = lerp(140.0, 45.0, t)
				sample = randf_range(-1.0, 1.0) * (1.0 - t) * 0.7
		phase = fmod(phase + freq / gen.mix_rate, 1.0)
		playback.push_frame(Vector2(sample, sample))
	
	get_tree().create_timer(0.3).timeout.connect(sfx.queue_free)
