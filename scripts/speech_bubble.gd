extends PanelContainer

@onready var label: Label = %Label

func say(msg: String) -> void:
	label.text = msg
	await create_tween().tween_property(self, "modulate", Color(1, 1, 1, 1), 0.75).finished
	await get_tree().create_timer(msg.length() / 10.0).timeout
	create_tween().tween_property(self, "modulate", Color(1, 1, 1, 0), 0.75)
