extends Node2D

@onready var chip_label: Label = $player_UI/Control/MarginContainer/Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameData.connect("update_ui", update_ui)
	update_ui()
	
	if (!GameData.player_died_yet):
		await DialogueManager.open_dialogue("The Dealer", [
			"Nyehehehehahahaha!",
			"In your foolish pursuit of riches, you fell into my trap!",
			"The wealth you owe me now is the reason you'll get clapped!",
			"Only in defeating me, can you live debt free...",
			"But that'll never happen! Now [shake rate=20.0 level=5 connected=1]DIE YOU BUG![/shake]",
		])
	
	MessageBus.emit_signal("activate_hand", 0)

func update_ui():
	chip_label.text = "Chips: " + str(GameData.chip_count)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
