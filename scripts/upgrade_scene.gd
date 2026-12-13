extends Node2D

signal box_opened

const CRANK_THRESH = 2.0
const CRANK_LEN = 80.0
const AMP = 10.0
const FREQ = 1.4

const BASE_HIT_COST = 20
const BASE_REDRAW_COST = 50
const BASE_BUST_CHANCE = 0.1

@onready var cam: Camera2D = $Camera2D

@onready var box: Node2D = $box
@onready var crank_sprite: Sprite2D = $box/crank

#--- sfx ---#
@onready var crank_sfx: AudioStreamPlayer = $crank_sfx
@onready var click_sfx: AudioStreamPlayer = $click_sfx
@onready var flip_sfx: AudioStreamPlayer = $flip_sfx
@onready var wow_sfx: AudioStreamPlayer = $wow_sfx
@onready var button_click_sfx: AudioStreamPlayer = $button_click_sfx
@onready var hit_success_sfx: AudioStreamPlayer = $hit_success_sfx
@onready var bust_sfx: AudioStreamPlayer = $bust_sfx

@onready var chip_icon: TextureRect = $CanvasLayer/Control/HBoxContainer/TextureRect
@onready var chip_indicator: HBoxContainer = $CanvasLayer/Control/HBoxContainer
@onready var chip_count_label: RichTextLabel = $CanvasLayer/Control/HBoxContainer/chip_count
@onready var white_flash: ColorRect = $CanvasLayer/Control/white_flash
@onready var light: Sprite2D = $box/light

#--- upgrade card ---#
@onready var upgrade: Panel = $CanvasLayer/Control/upgrade
@onready var card_back: Panel = $CanvasLayer/Control/upgrade/card_back
@onready var button_vbox: VBoxContainer = $CanvasLayer/Control/button_vbox
@onready var upgrade_name_label: RichTextLabel = $CanvasLayer/Control/upgrade/MarginContainer/VBoxContainer/upgrade_name
@onready var upgrade_desc: RichTextLabel = $CanvasLayer/Control/upgrade/MarginContainer/VBoxContainer/Panel/MarginContainer/RichTextLabel
@onready var upgrade_icon: TextureRect = $CanvasLayer/Control/upgrade/MarginContainer/VBoxContainer/TextureRect

@onready var hit_cost_label: Label = $CanvasLayer/Control/button_vbox/hit_cost_label
@onready var bust_chance_label: Label = $CanvasLayer/Control/button_vbox/bust_chance_label
@onready var redraw_cost_label: Label = $CanvasLayer/Control/button_vbox/redraw_cost_label

#--- upgrades ---#
var stat_to_upgrade: String = ""
var upgrade_value
var desc_text: String = ""

#--- hit, take, redraw functionality ---#
var redraw_cost: int = 100
var hit_cost: int = 50
var bust_chance: float = 0.4
var busted: bool = false

#--- screen shake ---#
var rand_strength: float = 50.0
var shake_fade: float = 5.0
var rng = RandomNumberGenerator.new()
var shake_strength: float = 0.0

#--- cranking ---#
var crank_start_pos: Vector2
var old_mouse_pos: Vector2
var mouse_speed: float
var cranked: bool = false
var cranking: bool = false
var old_sprite_frame: int

#--- animations ---#
var tween: Tween
@onready var box_anims: AnimationPlayer = $box_anims
var tick: float = 0.0
var tick2: float = 0.0
var paused: bool = false

func _unhandled_input(event: InputEvent) -> void:
	if (paused):
		return
	if (Input.is_action_just_pressed("attack")):
		if (!cranked):
			if (tween):
				tween.kill()
			cranking = true
			crank_start_pos = get_local_mouse_position()
	if (Input.is_action_just_released("attack")):
		if (cranking):
			var dist = (get_local_mouse_position() - crank_start_pos).length()
			if (mouse_speed > CRANK_THRESH and dist > CRANK_LEN):
				if (!cranked):
					box_opened.emit()
					crank_sfx.play()
					cranked = true
					camera_shake()
					tween = get_tree().create_tween()
					white_flash.modulate.a = 0.0
					white_flash.show()
					tween.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CIRC).tween_property(white_flash, "modulate:a", 1.0, 0.1).from(0.0)
					box.hide()
					card_back.show()
					update_ui()
					upgrade.show()
					upgrade.scale = Vector2.ZERO
					tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).tween_property(upgrade, "scale", Vector2.ONE, 0.25).from(Vector2.ZERO)
					tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC).tween_property(white_flash, "modulate:a", 0.0, 0.8).from(1.0)
					wow_sfx.play()
					
					var upgrade_data: Array = GameData.select_upgrade()
					set_card_data(upgrade_data[0], upgrade_data[1])
					
					await tween.finished
					flip_upgrade()
			var frame = crank_sprite.frame
			tween = get_tree().create_tween()
			tween.tween_property(crank_sprite, "frame", 0, 0.15).from(frame)
			tween.tween_property(box, "scale", Vector2.ONE, 0.2)
			cranking = false

func set_card_data(upgrade_name: String, data: Array):
	upgrade_name_label.text = "[u color=midnight_blue][wave amp=50.0 freq=5.0 connected=1][rainbow freq=1.0 sat=0.6 val=0.83 speed=1.0]{0}[/rainbow][/wave][/u]"
	upgrade_name_label.text = upgrade_name_label.text.format([upgrade_name])
	desc_text = data[0]
	upgrade_desc.text = desc_text
	upgrade_icon.texture = data[1]
	stat_to_upgrade = data[2]
	upgrade_value = data[3]
	
	upgrade_desc.text += GameData.format_upgrade(stat_to_upgrade, upgrade_value)

func _ready() -> void:
	MessageBus.emit_signal("cancel_dialogue")
	chip_indicator.show()
	GameData.connect("update_ui", update_ui)
	MessageBus.connect("pause_for_dialogue", pause_buttons)
	redraw_cost = BASE_REDRAW_COST
	reset_scene()
	
	if (!GameData.player_died_yet):
		paused = true
		await DialogueManager.open_dialogue("Shopkeep", [
			"Well, shoot, kid!",
			"Looks like ya got yerself into some good old-fashioned casino debt.",
			"Nothing some upgrades can't fix.",
			"You can crank open the box by [wave amp=30.0 freq=5.0 connected=1]pulling down with yer mouse.[/wave]",
			"Gotta crank pretty hard fer it to open, though! Give it a shot."
		])
		GameData.player_died_yet = true
		paused = false
		await box_opened
		await DialogueManager.open_dialogue("Shopkeep", [
			"There ya go!",
			"Now, there are a few options here for ya.",
			"You can [wave amp=30.0 freq=5.0 connected=1]HIT[/wave], which has a chance to upgrade the card slightly...",
			"But it can also cause yer upgrade to [wave amp=30.0 freq=5.0 connected=1]BUST[/wave], meaning the upgrade's destroyed.",
			"You can always [wave amp=30.0 freq=5.0 connected=1]RE-DRAW[/wave] if you don't like what ya got.",
			"Now let's go beat The Dealer! Here's 150 chips, on the house."
		])
		GameData.change_chip_count(150)
		update_ui()

func pause_buttons(flag: bool):
	for child in button_vbox.get_children():
		if (child is Button):
			child.disabled = flag
			if (flag):
				child.mouse_filter = Control.MOUSE_FILTER_IGNORE
			else:
				child.mouse_filter = Control.MOUSE_FILTER_STOP

func reset_scene():
	busted = false
	
	hit_cost = BASE_HIT_COST
	bust_chance = BASE_BUST_CHANCE
	
	desc_text = ""
	box.position = float_anim(tick)
	cranked = false
	box_anims.speed_scale = 0.6
	box_anims.play("sparkle")
	upgrade.hide()
	card_back.modulate = Color.WHITE
	card_back.hide()
	white_flash.hide()
	white_flash.modulate.a = 0.0
	disable_buttons(true)
	update_ui()

func disable_buttons(flag: bool):
	button_vbox.modulate.a = 1.0 - int(flag)
	button_vbox.scale = Vector2.ZERO
	for child in button_vbox.get_children():
		if (child is Button):
			child.disabled = flag
	

func update_ui():
	chip_count_label.text = "[wave amp=50.0 freq=5.0 connected=1]" + str(GameData.chip_count) + "[/wave]"
	hit_cost_label.text = "Cost: " + str(hit_cost)
	bust_chance_label.text = "Bust Chance: " + str(bust_chance * 100) + "%"
	redraw_cost_label.text = "Cost: " + str(redraw_cost)

func float_anim(t: float) -> Vector2:
	# trefoil knot?? -- pretty interesting!
	#box.position.x = AMP * (sin(FREQ * t) + 2 * sin(FREQ * 2 * t))
	#box.position.y = AMP * (cos(FREQ * t) - 2 * cos(FREQ * 2 * t))
	# infinity pattern
	var pos: Vector2
	pos.x = AMP * cos(FREQ * t)
	pos.y = box.position.x * sin(FREQ * t)
	return pos

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (!cranked):
		box.position = Vector2.ZERO + float_anim(tick)
		tick += delta
	tick2 += delta
	
	if (cranking):
		var crank_vector = get_local_mouse_position() - crank_start_pos
		var cranked_dist = crank_vector.y
		mouse_speed = (get_local_mouse_position() - old_mouse_pos).length()
		if (cranked_dist > CRANK_LEN):
			cranked_dist = CRANK_LEN
		if (sign(cranked_dist) < 0):
			cranked_dist = 0
		crank_sprite.frame = floor(7 - 7 * (CRANK_LEN - cranked_dist) / CRANK_LEN)
		var ratio = 1 - (CRANK_LEN - cranked_dist) / CRANK_LEN
		box.scale = Vector2.ONE * Vector2(max(1.0, 1.0 + 0.2 * ratio), min(1.0 - 0.2 * ratio, 1.0))
		if (crank_sprite.frame % 1 == 0
			and get_local_mouse_position() != old_mouse_pos
			and old_sprite_frame != crank_sprite.frame
			and !cranked):
			click_sfx.pitch_scale = 1.0 + 0.05 * crank_sprite.frame
			click_sfx.play()
		old_mouse_pos = get_local_mouse_position()
		old_sprite_frame = crank_sprite.frame
	
	if (shake_strength > 0):
		shake_strength = lerpf(shake_strength, 0, shake_fade * delta)
		cam.offset = random_offset()
	
	chip_icon.offset_transform_rotation = 0.0 + AMP / 60 * sin(FREQ * 2 * tick2)
	light.scale = Vector2(0.8, 0.8) + Vector2.ONE * 0.2 * sin(FREQ * 2 * tick2)
	light.rotation += delta / 2

func camera_shake():
	shake_strength = rand_strength

func random_offset() -> Vector2:
	return Vector2(rng.randf_range(-shake_strength, shake_strength), rng.randf_range(-shake_strength, shake_strength))

func flip_upgrade():
	if (tween):
		tween.kill()
	tween = get_tree().create_tween()
	tween.tween_property(upgrade, "scale:x", 0, 0.15).from(1.0)
	await tween.finished
	tween.kill()
	tween = get_tree().create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	card_back.hide()
	flip_sfx.pitch_scale = 1.0 + randf_range(-0.02, 0.02)
	flip_sfx.play()
	tween.set_parallel(true).tween_property(upgrade, "scale:x", 1.1, 0.2).from(0.0)
	tween.tween_property(upgrade, "scale:y", 1.1, 0.2).from(1.0)
	tween.chain().tween_property(upgrade, "scale", Vector2.ONE, 0.2).from(Vector2(1.1, 1.1))
	disable_buttons(false)
	tween.chain().tween_property(button_vbox, "scale", Vector2.ONE, 0.2).from(Vector2.ZERO)
	tween.tween_property(button_vbox, "modulate:a", 1.0, 0.2).from(0.0)
	await tween.finished
	tween.kill()

func _on_hit_button_pressed() -> void:
	button_click_sfx.play()
	if (busted):
		DialogueManager.open_dialogue("Shopkeep", ["Can't hit anymore. You've busted."])
		return
	
	if (make_purchase(hit_cost)):
		hit_cost += hit_cost * 0.2
		bust_chance += 0.1
		update_ui()
	else:
		return
	
	pause_buttons(true)
	var rand = RandomNumberGenerator.new()
	var p = rand.randf_range(0.0, 1.0)
	if (tween):
		tween.kill()
	tween = get_tree().create_tween().set_parallel(true)
	#tween.tween_property(upgrade, "modulate:v", 1, 0.25).from(15)
	tween.tween_property(upgrade, "scale:x", 0.0, 0.15).from(1.0)
	if (p <= bust_chance):
		#--- bust ---#
		busted = true
	else:
		#--- successful hit ---#
		upgrade_desc.text = desc_text
		upgrade_value += 1
		upgrade_desc.text += GameData.format_upgrade(stat_to_upgrade, upgrade_value)
	
	tween.chain().tween_property(upgrade, "scale:x", 1.0, 0.15).from(0.0)
	tween.tween_method(show_card_back, false, true, 0.0)
	await tween.tween_interval(1.0)
	tween.chain().tween_property(upgrade, "scale:x", 0.0, 0.15).from(1.0)
	tween.chain().tween_property(upgrade, "scale:x", 1.0, 0.15).from(0.0)
	tween.tween_method(show_card_back, true, false, 0.0)
	if (busted):
		tween.tween_property(card_back, "modulate", Color(0,0,0,1.0), 0.0).from(Color.WHITE)
		tween.tween_method(show_card_back, false, true, 0.0)
		await tween.finished
		bust_sfx.play()
	else:
		await tween.finished
		hit_success_sfx.play()
	tween.kill()
	pause_buttons(false)

func show_card_back(flag: bool):
	if (flag):
		card_back.show()
	else:
		card_back.hide()
	flip_sfx.pitch_scale = 1.0 + randf_range(-0.02, 0.02)
	flip_sfx.play()

func _on_redraw_button_pressed() -> void:
	button_click_sfx.play()
	
	if (make_purchase(redraw_cost)):
		redraw_cost += redraw_cost * 0.1
		update_ui()
	else:
		return
	
	if (tween):
		tween.kill()
	tween = get_tree().create_tween().set_parallel(true)
	
	#--- tween card ---#
	tween.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK).tween_property(upgrade, "scale:x", 0, 0.15).from(1.0)
	
	#--- tween buttons ---#
	disable_buttons(true)
	tween.tween_property(button_vbox, "scale", Vector2.ZERO, 0.2).from(Vector2.ONE)
	tween.tween_property(button_vbox, "modulate:a", 0.0, 0.2).from(1.0)
	
	tween.chain().set_ease(Tween.EASE_OUT).tween_property(box, "scale", Vector2.ONE, 0.8).from(Vector2.ZERO)
	box.position.y = -500.0
	var targ_y = float_anim(tick).y
	box.position.x = float_anim(tick).x
	box.show()
	tween.set_trans(Tween.TRANS_BOUNCE).tween_property(box, "position:y", targ_y, 1.0).from(-500.0)
	await tween.finished
	reset_scene()

func _on_take_button_pressed() -> void:
	button_click_sfx.play()
	if (!busted):
		GameData.upgrade_stat(stat_to_upgrade, upgrade_value)
	if (tween):
		tween.kill()
	tween = get_tree().create_tween().set_parallel(true)
	
	#--- tween card ---#
	tween.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK).tween_property(upgrade, "scale:x", 0, 0.15).from(1.0)
	
	#--- tween buttons ---#
	disable_buttons(true)
	tween.tween_property(button_vbox, "scale", Vector2.ZERO, 0.2).from(Vector2.ONE)
	tween.tween_property(button_vbox, "modulate:a", 0.0, 0.2).from(1.0)
	await tween.finished
	tween.kill()
	await Blackout.black_out()
	get_tree().change_scene_to_file("res://scenes/world.tscn")
	Blackout.black_in()

func make_purchase(cost) -> bool:
	if (GameData.chip_count < cost):
		DialogueManager.open_dialogue("Dicey", ["I don't have enough..."])
		return false
	else:
		GameData.chip_count -= cost
		return true
