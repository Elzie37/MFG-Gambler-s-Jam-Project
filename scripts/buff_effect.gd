class_name BuffEffect
extends Resource

@export var effect: Entity.actions
@export var magnitude: int

var used: bool = false
var used_on_save: bool = false

func save() -> void:
	used_on_save = used
