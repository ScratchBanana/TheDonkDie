class_name BossThrow extends State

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

func deactivate(hand_id: int):
	if (hand_id == id):
		transition.emit(self, "boss_idle")

func enter():
	if (!MessageBus.is_connected("deactivate_hand", deactivate)):
		MessageBus.connect("deactivate_hand", deactivate)
	if (!spawn_node):
		spawn_node = get_tree().get_first_node_in_group("Dealer")
	
	player = get_tree().get_first_node_in_group("Player")
	id = enemy.get_id()
	sprite.frame = 1
	disable_hitboxes(true)
	throw_wait = GameData.dealer_throw_wait_time
	move_speed = GameData.dealer_throw_move_speed
	num_throws = GameData.num_cards_thrown
	card_speed = GameData.dealer_throw_card_speed
	
	landing_pos = Vector2((id * 2 - 1) * 414.0, randf_range(-50.0, 333.0))
	idle_pos.x *= -(id * 2 - 1)
	var tween = get_tree().create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CIRC)
	var dist = (landing_pos - Vector2((id * 2 - 1) * idle_pos.x, idle_pos.y)).length()
	var t = dist / move_speed
	
	#--- move into position ---#
	tween.tween_property(enemy, "global_position", landing_pos, t).from(idle_pos)
	tween.tween_property(sprite, "position:y", 0.0, 0.5).from(-90.0)
	tween.tween_method(disable_hitboxes, true, false, 0.0)
	await tween.tween_interval(throw_wait)
	await tween.finished
	tween.kill()
	for i in range(num_throws):
		sprite.frame = 3
		throw_card()
		await get_tree().create_timer(throw_wait / 2).timeout
		sprite.frame = 1
		await get_tree().create_timer(throw_wait / 2).timeout
	tween = get_tree().create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	#--- move back to idle position ---#
	tween.tween_method(disable_hitboxes, false, true, 0.0)
	transition.emit(self, "boss_idle")

func disable_hitboxes(flag: bool):
	hit_box.disabled = flag
	hurt_box.monitoring = !flag

func throw_card():
	var card_instance = card.instantiate()
	spawn_node.call_deferred("add_child", card_instance)
	var dir = (player.global_position - enemy.global_position)
	if (GameData.get_dealer_phase() == 1):
		var travel_time = dir.length() / card_speed
		var predict_pos = player.global_position + player.velocity * travel_time
		dir = (predict_pos - enemy.global_position).normalized()
	card_instance.global_position = landing_pos
	card_instance.velocity = dir.normalized() * card_speed
	MessageBus.emit_signal("play_sfx", "boss_card_throw")

func update(delta: float):
	sprite.scale = lerp(sprite.scale, Vector2.ONE, 8.0 * delta)

func physics_update(delta: float):
	pass
	
