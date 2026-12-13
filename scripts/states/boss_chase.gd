class_name BossChase extends State

const ACCEL = 15.0
const CHASE_TIME = 2.0
const ATTACK_DIST = 10.0

@export var enemy: CharacterBody2D
@export var sprite: Sprite2D
@export var hurt_box: Area2D
@export var hit_box: CollisionShape2D

var id: int
var speed = 300.0
var player: CharacterBody2D
var time: float

func enter():
	if (!MessageBus.is_connected("deactivate_hand", deactivate)):
		MessageBus.connect("deactivate_hand", deactivate)
	sprite.frame = 1
	player = get_tree().get_first_node_in_group("Player")
	time = CHASE_TIME
	hit_box.disabled = true
	hurt_box.monitoring = false
	speed = GameData.chase_speed
	id = enemy.get_id()

func deactivate(hand_id: int):
	if (hand_id == id):
		transition.emit(self, "boss_idle")

func update(delta: float):
	pass

func physics_update(delta: float):
	if (time <= 0.0):
		transition.emit(self, "boss_smash")
	var dir = (player.global_position - enemy.global_position).normalized()
	if (time >= 0.0):
		enemy.velocity = lerp(enemy.velocity, dir * speed, ACCEL * delta)
		if ((player.global_position - enemy.global_position).length() < ATTACK_DIST):
			transition.emit(self, "boss_smash")
	time -= delta
	
