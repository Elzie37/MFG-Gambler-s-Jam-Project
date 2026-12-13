extends Entity

@onready var footsteps: AudioStreamPlayer2D = %Footsteps

func _on_footsteps_timer_timeout() -> void:
	footsteps.play()
