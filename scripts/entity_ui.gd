extends VBoxContainer

@onready var name_label: Label = %NameLabel
@onready var addiction_label: Label = %AddictionLabel
@onready var hp_bar: ProgressBar = %HPBar
@onready var hp_label: Label = %HPLabel
@onready var shield_label: Label = %ShieldLabel
@onready var special_label: Label = %SpecialLabel

func rename(new_name: String) -> void:
	name_label.text = new_name

func set_addiction(value: float) -> void:
	var decimal: String = ""
	if value != int(value):
		decimal = "." + str(int(value * 10) % 10)
	addiction_label.text = "Addiction: " + str(int(value)) + decimal + "/10"

func set_hp(value: int, maximum: int) -> void:
	hp_label.text = str(value) + "/" + str(maximum)
	var percent: float = float(value) / maximum * 100.0
	await create_tween().tween_property(hp_bar, "value", percent, 0.75).finished
	if hp_bar.value <= hp_bar.max_value * 0.3:
		hp_bar.modulate = Color.YELLOW
	else:
		hp_bar.modulate = Color.GREEN

func set_shield(amount: int, invulnerable: bool = false) -> void:
	shield_label.text = "Shield: " + str(amount)
	if invulnerable:
		shield_label.text = "Invulnerable"
func set_special(amount: int) -> void:
	special_label.text = "SP: " + str(amount)
