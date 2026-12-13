class_name Body
extends Panel

@onready var animation_player: AnimationPlayer = %AnimationPlayer

func attack() -> void:
	animation_player.play("attack")
	
func idle() -> void:
	animation_player.play("idle")
