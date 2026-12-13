class_name Enemy extends CharacterBody2D

const WADDLE_AMP = deg_to_rad(6.0)
const WADDLE_FREQ = 10
const SPEED = 600.0
const ACCEL = 2.5
const OFFSET_MAX = 75.0

# animation variables
@onready var sprite: Sprite2D = $Sprite2D
@onready var anims: AnimationPlayer = $anims
var recovering: bool = false
var tick = 0

var health: float = 3.0
var chips_amount: float = 10

enum types {
	CHASER,
	RUNNER
}

var type = types.RUNNER

var active: bool = false

#--- chaser variables ---#
var target_pos: Vector2 = Vector2.ZERO
var target_offset: Vector2 = Vector2.ZERO
var player: CharacterBody2D = null
var old_dir: Vector2 = Vector2.ZERO

#--- runner variable ---#
var direction: Vector2

func _ready() -> void:
	MessageBus.connect("pause_for_dialogue", die)

func spawn(pos: Vector2, t: int, p: CharacterBody2D):
	set_active(true)
	chips_amount = GameData.enemy_drop_value
	tick = 0
	anims.play("run")
	# type 0 is a chaser, tpe 1 is a runner
	self.global_position = pos
	type = types.values()[t]
	if (type == types.CHASER):
		var random_offset_dist = OFFSET_MAX * randf_range(0.0, 1.0)
		target_offset = Vector2.ONE.rotated(deg_to_rad(randf_range(0.0, 360.0))).normalized() * random_offset_dist
		player = p
		velocity = Vector2.ZERO
		old_dir = Vector2.ZERO
	else:
		direction = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()
		velocity = direction.normalized() * SPEED / 2

func set_active(value: bool):
	self.set_physics_process(value)

func _physics_process(delta: float) -> void:
	if (type == types.CHASER):
		if (self.global_position.distance_to(player.global_position) < OFFSET_MAX + 5.0):
			target_pos = player.global_position
		else:
			target_pos = player.global_position + target_offset
		var dir = old_dir
		# for animations
		if (dir.x > 0):
			sprite.flip_h = true
		else:
			sprite.flip_h = false
		
		# they can't see you when you jump
		if (player.get_grounded()):
			dir = (target_pos - self.global_position).normalized()
		velocity.x = lerp(velocity.x, dir.x * SPEED, ACCEL * delta)
		velocity.y = lerp(velocity.y, dir.y * SPEED, ACCEL * delta)
		old_dir = dir
	else:
		# runner logic!
		if (is_on_wall()):
			velocity = velocity.bounce(get_wall_normal())
		# for animations
		if (velocity.x > 0):
			sprite.flip_h = true
		else:
			sprite.flip_h = false
	move_and_slide()
	
	if (!recovering):
		tick += delta
		sprite.rotation = 0.0 + WADDLE_AMP * sin(WADDLE_FREQ * tick)

func _on_hurtbox_body_entered(body: Node2D) -> void:
	if (body is Bullet):
		MessageBus.emit_signal("reallocate_bullet", body)
		health -= body.get_dmg()
		sprite_flash()
		if (type == types.CHASER):
			velocity = Vector2.ZERO
			velocity += body.velocity
		if (health <= 0):
			MessageBus.emit_signal("reallocate_enemy", self)
			MessageBus.emit_signal("collect_chips", chips_amount * 2)
			anims.stop()
			return
		MessageBus.emit_signal("collect_chips", chips_amount)

func die(value: bool):
	MessageBus.emit_signal("reallocate_enemy", self)
	anims.stop()
	return

func sprite_flash() -> void:
	recovering = true
	var tween: Tween = get_tree().create_tween().set_parallel(true)
	MessageBus.emit_signal("play_sfx", "enemy_hit")
	tween.tween_property(sprite, "modulate:v", 1, 0.05).from(15)
	tween.tween_property(sprite, "scale", Vector2.ONE * 2, 0.5).from(Vector2(1.6, 1.6))
	tween.tween_property(sprite, "rotation", 0.0, 0.5).from(deg_to_rad(randf_range(-15, 15)))
	await tween.finished
	recovering = false
	
