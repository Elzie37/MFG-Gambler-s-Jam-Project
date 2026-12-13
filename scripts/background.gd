extends Node2D

@onready var clouds: Parallax2D = %Clouds
@onready var ground: Parallax2D = %Ground

func set_move_speed(spd: float) -> void:
	clouds.autoscroll.x = spd
	ground.autoscroll.x = spd
