extends CharacterBody2D

const SPEED = 300.0

@onready var anims: AnimationPlayer = $anims

func _ready() -> void:
	anims.play("spin")
	MessageBus.connect("pause_for_dialogue", delete_self)

func _physics_process(delta: float) -> void:
	move_and_slide()

func delete_self(flag: bool):
	queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	delete_self(true)
