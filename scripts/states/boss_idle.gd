class_name BossIdle extends State

const AMP = 20.0
const FREQ = 1.0
const ACCEL = 8.0

@export var enemy: CharacterBody2D
@export var idle_pos: Vector2
@export var idle_height: Vector2
@export var sprite: Sprite2D
@export var hurt_box: Area2D
@export var hit_box: CollisionShape2D

var tick = 0.0
var id: int
var set_idle_pos: bool = false
var wait_time: float
var active: bool = false

func enter():
	if (!MessageBus.is_connected("activate_hand", activate)):
		MessageBus.connect("activate_hand", activate)
	if (!MessageBus.is_connected("deactivate_hand", deactivate)):
		MessageBus.connect("deactivate_hand", deactivate)
	
	id = enemy.get_id()
	
	if (!set_idle_pos):
		if (id == 1):
			idle_pos.x *= -1
		set_idle_pos = true
	
	tick = 0.0
	sprite.frame = 0
	enemy.velocity = Vector2.ZERO
	hit_box.set_deferred("disabled", true)
	hurt_box.set_deferred("monitoring", false)
	sprite.position = idle_height
	wait_time = GameData.dealer_idle_wait_time
	if (active):
		await get_tree().create_timer(wait_time).timeout
		var rand = randi_range(0, 2)
		if (rand == 0):
			transition.emit(self, "boss_chase")
		elif (rand == 1):
			transition.emit(self, "boss_throw")
		else:
			transition.emit(self, "boss_swipe")

func update(delta: float):
	sprite.position = idle_height + Vector2.UP * AMP * sin(FREQ * tick)
	tick += delta

func set_active(value: bool):
	active = value

func activate(hand_id: int):
	if (hand_id == id):
		transition.emit(self, "boss_chase")
		active = true

func deactivate(hand_id: int):
	if (hand_id == id):
		transition.emit(self, "boss_idle")
		active = false

func physics_update(delta: float):
	enemy.global_position = lerp(enemy.global_position, idle_pos, ACCEL * delta)
