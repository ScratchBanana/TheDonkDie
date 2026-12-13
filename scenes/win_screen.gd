extends Node2D

@onready var button: Button = $CanvasLayer/Control/Button

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	button.disabled = true
	await DialogueManager.open_dialogue("Shopkeep", [
		"And that's how it's done!",
		"Couldn't be prouder, kid.",
		"Now don't go getting yerself into anymore trouble, alright?"
	])
	
	await get_tree().create_timer(1.0).timeout
	
	await DialogueManager.open_dialogue("EleventhAttic34 & Just_Kidding102", [
		"Thanks for playing our game! We hope you enjoyed."
	])
	
	button.disabled = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
