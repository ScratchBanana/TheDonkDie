extends CanvasLayer

@onready var anims: AnimationPlayer = $AnimationPlayer

func black_in():
	anims.play("black_in")

func black_out():
	anims.play("black_out")
	await anims.animation_finished
