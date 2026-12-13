extends Node

const MAX_CAPACITY = 15

var audio_streams: Array[AudioStreamPlayer]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	MessageBus.connect("play_sfx", play_sfx)

func play_sfx(name: String):
	var aud: AudioStreamPlayer
	if (audio_streams.size() < MAX_CAPACITY):
		aud = AudioStreamPlayer.new()
		audio_streams.append(aud)
		add_child(aud)
	else:
		aud = audio_streams[0]
		if aud.playing:
			aud.stop()
		audio_streams.remove_at(0)
	aud.pitch_scale = 1.0 + randf_range(-0.1, 0.1)
	match name:
		"enemy_hit":
			aud.stream = load("res://art/sfx/button_click.wav")
		"boss_hit":
			aud.stream = load("res://art/sfx/punch_sfx.mp3")
		"player_jump":
			aud.stream = load("res://art/sfx/jump_sfx.wav")
		"player_land":
			aud.stream = load("res://art/sfx/land_sfx.mp3")
		"player_shoot":
			aud.stream = load("res://art/sfx/clack_sfx.mp3")
		"boss_slam":
			aud.stream = load("res://art/sfx/table_slam_sfx.mp3")
		"boss_card_throw":
			aud.stream = load("res://art/sfx/card_flip.mp3")
		"boss_swipe":
			aud.stream = load("res://art/sfx/whoosh_sfx.mp3")
	aud.play()
	await aud.finished
	audio_streams.append(aud)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
