extends Node2D

@onready var chip_label: Label = $player_UI/Control/MarginContainer/Label
@onready var cam: Camera2D = $cam

#--- screen shake ---#
var rand_strength: float = 20.0
var shake_fade: float = 5.0
var rng = RandomNumberGenerator.new()
var shake_strength: float = 0.0

var hands_killed = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hands_killed = 0
	GameData.set_dealer_phase(1)
	GameData.connect("update_ui", update_ui)
	MessageBus.connect("shake_camera", camera_shake)
	MessageBus.connect("hand_killed", increment_hands_killed)
	update_ui()
	
	if (!GameData.player_died_yet):
		await DialogueManager.open_dialogue("The Dealer", [
			"Nyehehehehahahaha!",
			"In your foolish pursuit of riches, you fell into my trap!",
			"The wealth you owe me now is the reason you'll get clapped!",
			"Only in defeating me, can you live debt free...",
			"But that'll never happen! Now [shake rate=20.0 level=5 connected=1]DIE YOU BUG![/shake]",
		])
	
	MessageBus.emit_signal("deactivate_hand", 0)
	MessageBus.emit_signal("deactivate_hand", 1)
	MessageBus.emit_signal("activate_hand", 0)
	MessageBus.emit_signal("activate_hand", 1)

func increment_hands_killed():
	hands_killed += 1
	if (hands_killed == 2):
		if (GameData.get_dealer_phase() == 1):
			await DialogueManager.open_dialogue("Dealer", [
				"*Huff Huff Huff*",
				"It seems you can stand your own against my normal attacks...",
				"But let's see how you do when they're...",
				"[shake rate=20.0 level=5 connected=1]CRANKED[/shake]",
				"[shake rate=30.0 level=6 connected=1]TO[/shake]",
				"[shake rate=40.0 level=7 connected=1]ELEVEN!![/shake]"
			])
			await get_tree().create_timer(1.0).timeout
			GameData.set_dealer_phase(2)
			MessageBus.emit_signal("activate_hand", 0)
			MessageBus.emit_signal("activate_hand", 1)
		else:
			await DialogueManager.open_dialogue("Dealer", [
				"NOOOOOOO HOW COULD THIS BE??",
				"That you had the courage to take down... ME??",
				"Take your money and [shake rate=20.0 level=5 connected=1]LEAVE![/shake]"
			])
			await get_tree().create_timer(1.0).timeout

func update_ui():
	chip_label.text = "Chips: " + str(GameData.chip_count)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (shake_strength > 0):
		shake_strength = lerpf(shake_strength, 0, shake_fade * delta)
		cam.offset = random_offset()

func camera_shake():
	shake_strength = rand_strength

func random_offset() -> Vector2:
	return Vector2(rng.randf_range(-shake_strength, shake_strength), rng.randf_range(-shake_strength, shake_strength))
