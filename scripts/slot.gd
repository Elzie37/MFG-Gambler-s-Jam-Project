class_name Slot
extends PanelContainer

@export var buff: BuffEffect

@export var default_panel: StyleBox
@export var highlight_panel: StyleBox
@export var used_panel: StyleBox

@onready var shield: Panel = %Shield
@onready var sword: ColorRect = %Sword
@onready var heal_icon: ColorRect = %HealIcon
@onready var special_icon: Line2D = %SpecialIcon

@onready var icons: PanelContainer = %Icons
@onready var label: Label = %Label

func _ready() -> void:
	if buff.effect == Entity.actions.NOTHING:
		label.text = "Nothing!"
		return
	if buff.effect == Entity.actions.BUST:
		label.text = "BUST!"
		self_modulate = Color.WHITE
		return
	
	var mag: String = " "
	if buff.magnitude > 0:
		mag += "+"
		self_modulate = Color.GREEN
	else:
		mag = " "
		self_modulate = Color.RED
	mag += str(buff.magnitude)
	match buff.effect:
		Entity.actions.ATTACK:
			sword.show()
			label.text = "Damage"
		Entity.actions.BLOCK:
			shield.show()
			label.text = "Block"
		Entity.actions.HEAL:
			heal_icon.show()
			label.text = "Healing power"
			mag += "0%"
		Entity.actions.SPECIAL:
			special_icon.show()
			label.text = "Special points"
	label.text += mag

func set_used(used: bool):
	buff.used = used
	if buff.used:
		add_theme_stylebox_override("panel", used_panel)
	else:
		add_theme_stylebox_override("panel", default_panel)

func highlight(on: bool):
	if on:
		add_theme_stylebox_override("panel", highlight_panel)
	else:
		add_theme_stylebox_override("panel", default_panel)
