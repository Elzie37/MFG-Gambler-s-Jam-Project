extends Panel

@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var footsteps_timer: Timer = %FootstepsTimer
@onready var footsteps: AudioStreamPlayer2D = %Footsteps

func walk() -> void:
	animation_player.play("running", -1, 2.0)
	await get_tree().create_timer(0.17).timeout
	footsteps.play()
	footsteps_timer.start()

func idle() -> void:
	animation_player.play("idle")
	footsteps_timer.stop()

func attack() -> void:
	animation_player.play("attack")
