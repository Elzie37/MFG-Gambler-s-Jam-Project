extends PanelContainer

const SLOT_SCENE: PackedScene = preload("res://slot_machine/slot.tscn")

@export var effects: Array[BuffEffect] = []

@onready var v_box: VBoxContainer = %VBoxContainer
@onready var scroll_container: ScrollContainer = %ScrollContainer

func _ready() -> void:
	for effect: BuffEffect in effects:
		var slot: Slot = SLOT_SCENE.instantiate()
		slot.buff = effect
		v_box.add_child(slot)

func get_selected_slot() -> Slot:
	var index: int = 0
	
	@warning_ignore("integer_division")
	index = int((scroll_container.scroll_vertical + 30) / 150)
	if scroll_container.scroll_vertical % 150 > 35 && scroll_container.scroll_vertical % 150 < 120:
		return null
	return v_box.get_child(index)

func check_all_used() -> bool:
	for buff: BuffEffect in effects:
		if !buff.used:
			return false
	return true

func reset_all() -> void:
	for slot: Slot in v_box.get_children():
		slot.set_used(false)

func save() -> void:
	for buff: BuffEffect in effects:
		buff.save()

func reload() -> void:
	for slot: Slot in v_box.get_children():
		slot.set_used(slot.buff.used_on_save)
