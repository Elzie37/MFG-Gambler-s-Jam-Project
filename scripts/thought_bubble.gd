extends Panel

@onready var shield: Panel = %Shield
@onready var sword: ColorRect = %Sword
@onready var heal_icon: ColorRect = %HealIcon
@onready var special_icon: Line2D = %SpecialIcon

@onready var icons: Control = %Icons
@onready var label: Label = %Label

func set_intention(action: Entity.actions, magnitude: int) -> void:
	for child: Node in icons.get_children():
		child.hide()
	match action:
		Entity.actions.ATTACK:
			sword.show()
			label.modulate = Color.RED
		Entity.actions.BLOCK:
			shield.show()
			label.modulate = Color.TEAL
		Entity.actions.HEAL:
			heal_icon.show()
			label.modulate = Color.OLIVE_DRAB
		Entity.actions.SPECIAL:
			special_icon.show()
		Entity.actions.NOTHING:
			label.modulate = Color.DIM_GRAY
	label.text = str(magnitude)
