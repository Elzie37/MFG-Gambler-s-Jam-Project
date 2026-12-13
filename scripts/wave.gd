class_name Wave
extends Node2D

@export var enemies: Dictionary[Character, PackedScene]
@export var wave: int = 1

func add_enemies() -> void:
	for i: int in enemies.size():
		var enemy: Entity = enemies.values()[i].instantiate()
		enemy.character = enemies.keys()[i]
		add_child(enemy)
		enemy.position = Vector2.ZERO
		enemy.position.x += i * 150

func save() -> void:
	for child: Entity in get_children():
		child.character.save(child)

func reload() -> void:
	pass
