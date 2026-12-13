extends Node2D

@onready var music: AudioStreamPlayer = $AudioStreamPlayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Blackout.black_in()
	music.volume_linear = 0.0
	music.play()
	var tween = get_tree().create_tween()
	tween.tween_property(music, "volume_linear", 0.05, 2.0).from(0.0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	await Blackout.black_out()
	get_tree().change_scene_to_file("res://scenes/world.tscn")
	Blackout.black_in()
