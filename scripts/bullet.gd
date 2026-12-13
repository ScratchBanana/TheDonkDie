class_name Bullet extends CharacterBody2D

@onready var on_screen_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D
@onready var sprite: Sprite2D = $Sprite2D
var active = false
var dmg: float = 0.0

func shoot(pos: Vector2, vel: float, dir: Vector2, damage):
	self.global_position = pos
	self.velocity = dir.normalized() * vel
	self.dmg = damage
	self.rotate(dir.angle())
	sprite.frame = randi_range(0, 3)
	set_physics_process(true)
	set_active(true)

func get_dmg() -> float:
	return dmg

func set_active(value: bool):
	active = value

func _physics_process(_delta: float) -> void:
	move_and_slide()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	if (!active):
		return
	MessageBus.emit_signal("reallocate_bullet", self)
	set_active(false)
	velocity = Vector2.ZERO
