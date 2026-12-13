extends CanvasLayer

signal proceed
signal dialogue_finished

@onready var speaker_name: Label = $Control/MarginContainer/VBoxContainer/speaker_name
@onready var dialogue_label: RichTextLabel = $Control/MarginContainer/VBoxContainer/dialogue_label

var can_proceed: bool = false
var can_skip: bool = false
var skip: bool = false
var speaking: bool = false

var tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	MessageBus.connect("cancel_dialogue", cancel_dialogue)
	speaker_name.text = ""
	dialogue_label.text = ""

func _unhandled_input(_event: InputEvent) -> void:
	if (Input.is_action_just_pressed("attack")):
		if (!can_proceed and can_skip and !skip):
			skip = true
		elif (can_proceed):
			emit_signal("proceed")

func open_dialogue(n: String, lines: Array[String]):
	#--- if already speaking, don't open dialogue ---#
	if (speaking):
		return
	
	#--- initial setup + animation ---#
	can_skip = false
	speaking = true
	skip = false
	MessageBus.emit_signal("pause_for_dialogue", true)
	speaker_name.text = n
	dialogue_label.text = ""
	can_proceed = false
	tween = get_tree().create_tween().set_parallel(true)
	tween.tween_property(speaker_name, "visible_characters", n.length(), 0.5).from(0)
	tween.tween_property(speaker_name, "modulate:a", 1, 0.5).from(0)
	await tween.finished
	
	tween.kill()
	await get_tree().create_timer(1.0).timeout
	
	#--- actual speaking ---#
	can_skip = true
	for i in range(lines.size()):
		dialogue_label.visible_characters = 0
		dialogue_label.text = lines[i]
		can_proceed = false
		for c in lines[i]:
			if (skip):
				dialogue_label.visible_characters = lines[i].length()
				continue
			dialogue_label.visible_characters += 1
			await get_tree().create_timer(0.03).timeout
		await get_tree().create_timer(0.1).timeout
		skip = false
		can_proceed = true
		await proceed
	
	close_dialogue(lines[lines.size() - 1].length())

func cancel_dialogue():
	if (tween):
		tween.kill()
	speaker_name.text = ""
	speaker_name.visible_characters = 0
	dialogue_label.text = ""
	dialogue_label.visible_characters = 0
	speaker_name.modulate.a = 0
	speaking = false
	emit_signal("dialogue_finished")
	MessageBus.emit_signal("pause_for_dialogue", false)

func close_dialogue(line_length: int):
	tween = get_tree().create_tween().set_parallel(true)
	tween.tween_property(speaker_name, "visible_characters", 0, 0.5).from(speaker_name.text.length())
	tween.tween_property(dialogue_label, "visible_characters", 0, 0.5).from(line_length)
	tween.tween_property(speaker_name, "modulate:a", 0, 0.5).from(1)
	await tween.finished
	tween.kill()
	speaker_name.text = ""
	dialogue_label.text = ""
	speaker_name.modulate.a = 0
	speaking = false
	emit_signal("dialogue_finished")
	MessageBus.emit_signal("pause_for_dialogue", false)
