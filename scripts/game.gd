extends Node2D

const MOVE_SPD: float = -150.0

@onready var enemies: Node2D = %Enemies
@onready var background: Node2D = %Background
@onready var player: Entity = %Player
@onready var dialogue_box: Dialogue = %DialogueBox
@onready var slot_machine: CanvasLayer = %SlotMachine
@onready var music: AudioStreamPlayer = %Music
@onready var turn_label: Label = %TurnLabel
@onready var info: CanvasLayer = %Info
@onready var death_screen: CanvasLayer = %DeathScreen
@onready var noncurrent_waves: Node2D = %NoncurrentWaves

var turn_order: Array[Entity]
var turn_index: int = 0
var saved_turn_index: int = 0

func _ready() -> void:
	dialogue_box.hide()
	start_next_wave()
	start_moving()

func start_next_wave() -> void:
	if enemies.get_children().size() > 0:
		enemies.get_child(0).queue_free()
	if noncurrent_waves.get_child_count() > 0:
		var next_wave: Wave = noncurrent_waves.get_child(0)
		next_wave.reparent(enemies)
		next_wave.position = Vector2.ZERO
		next_wave.add_enemies()
		enemies.wave += 1

func start_moving() -> void:
	enemies.position.x = enemies.start_position
	enemies.velocity = MOVE_SPD
	background.set_move_speed(MOVE_SPD)
	player.walk()
	slot_machine.can_choose = false

func stop_moving() -> void:
	enemies.velocity = 0
	background.set_move_speed(0)
	player.idle()

func start_dialogue() -> void:
	dialogue_box.show()
	dialogue_box.cur_index = 0
	dialogue_box.cur_convo = 10 * enemies.get_child(0).wave
	dialogue_box.all_dialogues[dialogue_box.cur_convo][0].call()

func start_battle() -> void:
	music.get_stream_playback().switch_to_clip_by_name("Battle")
	turn_order.clear()
	turn_order.append(player)
	slot_machine.reset_all()
	player.thought_bubble.show()
	player.change_shield(player.get_block())
	for child: Entity in enemies.get_child(0).get_children():
		turn_order.append(child)
		child.opponent = player
		child.change_shield(child.get_block())
		child.pick_action()
		child.thought_bubble.show()
	player.opponent = turn_order[1]
	

func start_turns(first_time: bool = false) -> void:
	turn_index = 0
	dialogue_box.hide()
	if first_time:
		save_game()
	while player.cur_hp > 0 && turn_order.size() > 1:
		turn_label.text = "Current turn: " + str(turn_order[turn_index].character.char_name)
		turn_order[turn_index].take_turn()
		await turn_order[turn_index].turn_ended
		turn_index += 1
		if turn_order.size() > 0:
			turn_index %= turn_order.size()
		#await get_tree().create_timer(0.5).timeout

func save_game() -> void:
	enemies.get_child(0).save()
	player.character.save(player)
	slot_machine.save()
	saved_turn_index = turn_index

func reload_battle() -> void:
	turn_order[turn_index].turn_ended.emit()
	player.character.reload(player)
	for enemy: Entity in enemies.get_child(0).get_children():
		enemy.queue_free()
	enemies.get_child(0).add_enemies()
	start_battle()
	for enemy: Entity in enemies.get_child(0).get_children():
		enemy.character.reload(enemy)
	slot_machine.reload()
	death_screen.hide()
	turn_index = saved_turn_index
	start_turns()
	

func battle_over() -> void:
	var cur_entity: Entity = turn_order[turn_index]
	turn_order.clear()
	cur_entity.turn_ended.emit()
	enemies.get_child(0).queue_free()
	start_next_wave()
	start_moving()

func _on_enemies_reached_position(wave_num: int) -> void:
	stop_moving()
	start_dialogue()

func _on_child_entered_tree(node: Node) -> void:
	if node is Entity:
		if !node.gamble.is_connected(_on_entity_gambles):
			node.gamble.connect(_on_entity_gambles)
		if !node.died.is_connected(_on_entity_died):
			node.died.connect(_on_entity_died)

func _on_entity_gambles(entity: Entity) -> void:
	slot_machine.can_choose = true
	entity.change_hp(-entity.get_gamble_cost(), true)
	slot_machine.entity_gambles(entity)

func _on_entity_died(entity: Entity) -> void:
	entity.gamble.disconnect(_on_entity_gambles)
	if turn_order.find(entity) < turn_index:
		turn_index -= 1
	turn_order.erase(entity)
	entity.died.disconnect(_on_entity_died)
	if entity.is_in_group("is_player"):
		game_over()
		return
	else:
		if turn_order.size() > 1:
			player.opponent = turn_order[1]
		else:
			battle_over()
	entity.queue_free()

func game_over() -> void:
	death_screen.show()

#Dialogue functions
func _on_dialogue_box_start_battle() -> void:
	if dialogue_box.cur_convo == 10:
		enemies.get_child(0).get_child(0).take_turn()
	dialogue_box.hide()
	start_battle()


func _on_dialogue_box_show_slot_machine() -> void:
	dialogue_box.animating = true
	var tween: Tween = create_tween()
	tween.tween_property(dialogue_box, "modulate", Color(1, 1, 1, 0), 0.5)
	await tween.finished
	slot_machine.show()
	tween.kill()
	await get_tree().create_timer(1).timeout
	tween = create_tween()
	tween.tween_property(dialogue_box, "modulate", Color(1, 1, 1, 1), 0.5)
	dialogue_box.advance_dialogue()
	await tween.finished
	tween.kill()
	dialogue_box.animating = false


func _on_dialogue_box_oozey_attack() -> void:
	dialogue_box.animating = true
	player.pick_action(Entity.actions.HEAL)
	start_battle()
	slot_machine.can_choose = false
	for child: Entity in enemies.get_child(0).get_children():
		child.pick_action(Entity.actions.ATTACK)
	var oozey: Entity = enemies.get_child(0).get_child(0)
	turn_label.text = "Current turn: " + str(oozey.character.char_name)
	await get_tree().create_timer(0.75).timeout
	await oozey.basic_attack()
	oozey.pick_action(Entity.actions.BLOCK)
	dialogue_box.advance_dialogue()
	turn_label.text = "Current turn: Slimey the Slime"
	dialogue_box.animating = false


func _on_dialogue_box_slimey_attack() -> void:
	dialogue_box.animating = true
	enemies.get_child(0).get_child(1).say("Sure, I'll try out this slot machine.")
	_on_entity_gambles(enemies.get_child(0).get_child(1))
	slot_machine.can_choose = false
	dialogue_box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	dialogue_box.custom_maximum_size.x = 750
	dialogue_box.reset_size()
	dialogue_box.advance_dialogue()
	dialogue_box.animating = false


func _on_dialogue_box_wait_for_attack_down() -> void:
	dialogue_box.animating = true
	slot_machine.waiting_for_tiple_dmg_down = true
	slot_machine.can_choose = true
	await slot_machine.chosen
	slot_machine.can_choose = false
	slot_machine.waiting_for_tiple_dmg_down = false
	dialogue_box.advance_dialogue()
	turn_label.text = "Current turn: Fated Hero"
	dialogue_box.animating = false


func _on_info_button_pressed() -> void:
	info.visible = !info.visible


func _on_dialogue_box_slimey_turn() -> void:
	await enemies.get_child(0).get_child(1).take_turn()
	start_turns(true)
