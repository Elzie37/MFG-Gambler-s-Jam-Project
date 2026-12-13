extends Node2D

signal reached_position(wave_num: int)

var start_position: float = 1267.0
var stop_position: float = 400.0
var velocity: float = 0.0

var wave: int = 0

func _physics_process(delta: float) -> void:
	position.x += velocity * delta
	if int(velocity) != 0 && abs(position.x - stop_position) <= abs(velocity * delta):
		reached_position.emit(wave)
