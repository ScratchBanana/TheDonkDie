class_name BossSwipe extends State

const ACCEL = 15.0
const ATTACK_DIST = 10.0

@export var idle_pos: Vector2
@export var enemy: CharacterBody2D
@export var sprite: Sprite2D
@export var hurt_box: Area2D
@export var hit_box: CollisionShape2D

@onready var card = preload("res://scenes/boss_card.tscn")

var throw_wait
var card_speed
var num_throws
var move_speed
var player: CharacterBody2D
var id: int

var landing_pos: Vector2

var spawn_node: Node2D

func enter():
	if (!MessageBus.is_connected("deactivate_hand", deactivate)):
		MessageBus.connect("deactivate_hand", deactivate)
	if (!spawn_node):
		spawn_node = get_tree().get_first_node_in_group("Dealer")
	
	player = get_tree().get_first_node_in_group("Player")
	id = enemy.get_id()
	sprite.frame = 1
	disable_hitboxes(true)
	
	landing_pos = Vector2((id * 2 - 1) * 414.0, 260.0)
	
	if (id == 0):
		idle_pos.x = -414.0
	else:
		idle_pos.x = 414.0
	
	var tween = get_tree().create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC)
	var dist = (landing_pos - Vector2((id * 2 - 1) * idle_pos.x, idle_pos.y)).length()
	var t = dist / 400.0
	
	#--- move into position ---#
	tween.tween_property(enemy, "global_position", landing_pos, t).from(idle_pos)
	tween.tween_property(sprite, "position:y", 0.0, 0.5).from(-90.0)
	tween.tween_method(disable_hitboxes, true, false, 0.0)
	await tween.finished
	sprite.frame = 0
	var target_pos = Vector2(-landing_pos.x, landing_pos.y)
	tween = get_tree().create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC)
	tween.tween_property(enemy, "global_position", target_pos, 1.0).from(landing_pos)
	MessageBus.emit_signal("play_sfx", "boss_swipe")
	for i in range(3):
		MessageBus.emit_signal("spawn_enemy", enemy.global_position, 1)
		await get_tree().create_timer(0.333).timeout
	await get_tree().create_timer(1.0).timeout
	#--- move back to idle position ---#
	tween = get_tree().create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC)
	tween.tween_method(disable_hitboxes, false, true, 0.0)
	await tween.finished
	tween.kill()
	transition.emit(self, "boss_idle")

func deactivate(hand_id: int):
	if (hand_id == id):
		transition.emit(self, "boss_idle")

func disable_hitboxes(flag: bool):
	hit_box.disabled = flag
	hurt_box.monitoring = !flag

func update(delta: float):
	sprite.scale = lerp(sprite.scale, Vector2.ONE, 8.0 * delta)

func physics_update(delta: float):
	pass
	
