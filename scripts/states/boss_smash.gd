class_name BossSmash extends State

@export var enemy: CharacterBody2D
@export var hitbox_collider: CollisionShape2D
@export var hurtbox: Area2D
@export var sprite: Sprite2D
@export var idle_pos: Vector2
@export var smash_particles: CPUParticles2D

var id: int
var player: CharacterBody2D
var tween: Tween
var wait_time: float

func enter():
	if (!MessageBus.is_connected("deactivate_hand", deactivate)):
		MessageBus.connect("deactivate_hand", deactivate)
	
	id = enemy.get_id()
	enemy.velocity = Vector2.ZERO
	hitbox_collider.disabled = true
	hurtbox.monitoring = false
	sprite.frame = 1
	player = get_tree().get_first_node_in_group("Player")
	wait_time = GameData.smash_wait_time
	
	#--- the smash ---#
	tween = get_tree().create_tween().set_ease(Tween.EASE_OUT).set_parallel(true)
	tween.set_trans(Tween.TRANS_CIRC).tween_property(sprite, "position:y", idle_pos.y - 40.0, 0.2).from(idle_pos.y)
	
	tween.chain().set_trans(Tween.TRANS_BACK).tween_property(sprite, "position:y", 0.0, 0.3).from(idle_pos.y + 20.0)
	tween.tween_method(tween_enable_hitbox, false, true, 0.0)
	
	#--- the lift ---#
	tween.tween_property(sprite, "scale", Vector2(1.5, 0.6), 0.3).from(Vector2.ONE)
	tween.tween_method(tween_spawn_enemy, 0, GameData.num_bugs_smash_spawns, 0.0)
	tween.tween_interval(wait_time)
	tween.chain().tween_method(tween_enable_hitbox, true, false, 0.0)
	tween.chain().tween_property(sprite, "scale", Vector2.ONE, 0.3).from(Vector2(1.5, 0.6))
	tween.tween_property(sprite, "position:y", idle_pos.y, 0.3).from(0.0)
	await tween.finished
	tween.kill()
	
	transition.emit(self, "boss_idle")

func deactivate(hand_id: int):
	if (hand_id == id):
		transition.emit(self, "boss_idle")

func tween_spawn_enemy(count: int):
	for i in range(count):
		MessageBus.emit_signal("spawn_enemy", enemy.global_position, 0)
	smash_particles.emitting = true
	MessageBus.emit_signal("shake_camera")
	MessageBus.emit_signal("play_sfx", "boss_slam")

func tween_enable_hitbox(flag: bool):
	hurtbox.monitoring = flag
	if (flag):
		await get_tree().create_timer(0.08).timeout
	hitbox_collider.disabled = !flag

func update(delta: float):
	pass
