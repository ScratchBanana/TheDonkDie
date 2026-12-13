extends CharacterBody2D

signal killed

const MAX_HEALTH: float = 100.0

var health: float

@export var id: int

@onready var hand_sprite: Sprite2D = $hand_sprite
@onready var hitbox_collider: CollisionShape2D = $hitbox_collider
@onready var hurtbox: Area2D = $hurtbox

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if (id == 1):
		hand_sprite.flip_h = true
	health = GameData.dealer_health

func get_id():
	return id

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	hitbox_collider.position = hand_sprite.position
	hurtbox.position = hand_sprite.position
	move_and_slide()

func _on_hurtbox_body_entered(body: Node2D) -> void:
	if (body is Bullet):
		MessageBus.emit_signal("reallocate_bullet", body)
		health -= body.get_dmg()
		sprite_flash()
		if (health <= 0):
			MessageBus.emit_signal("hand_killed")
			MessageBus.emit_signal("deactivate_hand", id)

func sprite_flash() -> void:
	var tween: Tween = get_tree().create_tween()
	MessageBus.emit_signal("play_sfx", "boss_hit")
	tween.tween_property(hand_sprite, "modulate:v", 1, 0.1).from(15)
	await tween.finished
