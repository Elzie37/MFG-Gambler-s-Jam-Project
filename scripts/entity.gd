class_name Entity
extends Node2D

enum actions {ATTACK, BLOCK, HEAL, SPECIAL, NOTHING, BUST}

const BASE_GAMBLE_COST: float = 0.3
const BASE_ADDICTION_CHANGE: float = 0.8
var addiction_change_mult: float = 1.0
var gamble_cost_mult: float = 1.0

signal gamble(gambler: Entity)
signal gamble_ended
signal died(dead: Entity)
signal turn_ended

@export var character: Character

@export var max_hp: int = 15
var cur_hp: int = max_hp
@export var damage: int = 10
var damage_mod: int = 0
var incoming_damage_mult: float = 1.0
var instakill: bool = false
@export var block: int = 3
var block_mod: int = 0
var invulnerable: bool = false
@export var healing: int = 5
var healing_mult: float = 1.0

var cur_shield: int = 0

var prev_position: Vector2 = position

var intention: actions = actions.ATTACK
var opponent: Entity

@onready var entity_ui: VBoxContainer = %EntityUI
@onready var body: Panel = %Body
@onready var speech_bubble: PanelContainer = %SpeechBubble
@onready var thought_bubble: Panel = %ThoughtBubble
@onready var hurt: AudioStreamPlayer2D = %Hurt
@onready var heal: AudioStreamPlayer2D = %Heal

func _ready() -> void:
	cur_hp = max_hp
	idle()
	character.addiction = character.initial_addiction
	character.cur_special_uses = character.max_special_uses
	body.self_modulate = character.self_mod
	entity_ui.rename(character.char_name)
	entity_ui.set_addiction(character.addiction)
	entity_ui.set_hp(cur_hp, max_hp)
	entity_ui.set_special(character.cur_special_uses)
	thought_bubble.hide()
	await entity_ui.resized
	entity_ui.position.x = body.position.x + body.size.x / 2.0 - entity_ui.size.x / 2.0

func walk() -> void:
	if body.has_method("walk"):
		body.walk()
	else:
		idle()

func idle() -> void:
	if body.has_method("idle"):
		body.idle()

func attack() -> void:
	if body.has_method("attack"):
		body.attack()
	else:
		idle()

func walk_to_front() -> void:
	prev_position = position
	if position.x != 0:
		walk()
	if !is_in_group("is_player"):
		await create_tween().tween_property(self, "position:x", 0, 0.5).finished
	else:
		await create_tween().tween_property(self, "position:x", 200, 0.5).finished

func take_turn() -> void:
	damage_mod = 0
	block_mod = 0
	healing_mult = 1
	change_shield(-cur_shield)
	change_shield(get_block())
	if decide_to_gamble():
		await gamble_ended
	match intention:
		actions.ATTACK:
			await basic_attack()
		actions.BLOCK:
			change_shield(get_block())
			await get_tree().create_timer(0.5).timeout
		actions.HEAL:
			await change_hp(max(get_healing(), 1))
		actions.SPECIAL:
			await character.use_special(self, opponent)
		actions.NOTHING:
			await get_tree().create_timer(0.5).timeout
	turn_ended.emit()
	pick_action()
	
	

func basic_attack() -> void:
	thought_bubble.hide()
	await walk_to_front()
	attack()
	await get_tree().create_timer(body.animation_player.get_animation("attack").length * 0.7).timeout
	damage_opponent(basic_attack_damage())
	await get_tree().create_timer(body.animation_player.get_animation("attack").length * 0.3).timeout
	await create_tween().tween_property(self, "position:x", prev_position.x, 0.5).finished
	idle()
	if opponent:
		pick_action()
	thought_bubble.show()

func basic_attack_damage() -> int:
	@warning_ignore("narrowing_conversion")
	return get_damage() * opponent.incoming_damage_mult

func change_shield(amount: int) -> void:
	cur_shield = max(cur_shield + amount, 0)
	entity_ui.set_shield(cur_shield, invulnerable)

func say(msg: String) -> void:
	speech_bubble.say(msg)

func damage_opponent(amount: int) -> void:
	if instakill:
		opponent.change_hp(-opponent.max_hp * 99)
		instakill = false
		return
	opponent.change_hp(-max(1, amount))
	

func change_hp(by: int, ignore_shield: bool = false) -> void:
	if by < 0:
		if invulnerable && !ignore_shield:
			make_invulnerable(false)
			return
		if cur_shield > 0 && !ignore_shield:
			by = min(by + cur_shield, 0)
			change_shield(by)
		hurt.play()
		say(character.hurt_dialogues.pick_random())
	elif by > 0:
		heal.play()
	cur_hp = clamp(cur_hp + by, 0, max_hp)
	await entity_ui.set_hp(cur_hp, max_hp)
	if cur_hp <= 0:
		die()
	
func change_SP(by: int) -> void:
	character.cur_special_uses += by
	entity_ui.set_special(character.cur_special_uses)

func die() -> void:
	died.emit(self)

func decide_to_gamble() -> bool:
	if intention != actions.NOTHING && randf_range(0, 10) < character.addiction && (cur_hp > get_gamble_cost()):
		say(character.gamble_dialogues.pick_random())
		gamble.emit(self)
		return true
	return false

func pick_action(action: actions = actions.BUST) -> void:
	if action == actions.BUST:
		intention = character.get_next_action()
	else:
		intention = action
	
	var magnitude: int = 0
	match intention:
		actions.ATTACK:
			magnitude = basic_attack_damage()
		actions.BLOCK:
			magnitude = get_block()
		actions.HEAL:
			magnitude = get_healing()
	
	thought_bubble.set_intention(intention, magnitude)

func stun() -> void:
	intention = actions.NOTHING
	thought_bubble.set_intention(intention, 0)

#Stats
func get_damage() -> int:
	return damage + damage_mod
func get_block() -> int:
	return block + block_mod
func get_healing() -> int:
	@warning_ignore("narrowing_conversion")
	return (float(healing) * healing_mult + 0.9)
func get_gamble_cost() -> int:
	@warning_ignore("narrowing_conversion")
	return max_hp * (BASE_GAMBLE_COST * gamble_cost_mult)
func get_addiction_change() -> float:
	return BASE_ADDICTION_CHANGE * addiction_change_mult
func change_addiction(amount: float) -> void:
	if character.addiction > 10 && amount < 0:
		amount = min(-0.1, amount / (character.addiction  - 9.0))
	character.addiction = max(character.addiction + amount, 0)
	entity_ui.set_addiction(character.addiction)

func slot_effect(effect: BuffEffect, remove: bool = false) -> void:
	var mag: int = effect.magnitude
	if remove:
		mag *= -1
	match effect.effect:
		actions.ATTACK:
			damage_mod += mag
		actions.BLOCK:
			block_mod += mag
		actions.HEAL:
			healing_mult += float(mag) / 10.0
		actions.SPECIAL:
			change_SP(mag)
	pick_action(intention)

func make_invulnerable(inv: bool) -> void:
	invulnerable = inv
	entity_ui.set_shield(cur_shield, invulnerable)

#Addiction changes
func bustOn1() -> void:
	character.addiction -= get_addiction_change() * 2
	say(character.total_loss_dialogues.pick_random())
	gamble_ended.emit()
func bustOn2(first_effect: BuffEffect) -> void:
	if first_effect.effect == actions.NOTHING:
		character.addiction -= get_addiction_change()
		say(character.nothing_dialogues.pick_random())
	elif first_effect.magnitude > 0:
		character.addiction += get_addiction_change() * 0.5
		say(character.close_loss_dialogues.pick_random())
	else:
		character.addiction += get_addiction_change() * 0.5
		say(character.close_call_dialogues.pick_random())
	slot_effect(first_effect, true)
	gamble_ended.emit()
func bustOn3(first_effect: BuffEffect, second_effect: BuffEffect) -> void:
	if first_effect.effect == actions.NOTHING && second_effect.effect == actions.NOTHING:
		character.addiction -= get_addiction_change()
		say(character.nothing_dialogues.pick_random())
	elif first_effect.magnitude > 0 && second_effect.magnitude > 0:
		character.addiction += get_addiction_change() * 2
		say(character.close_loss_dialogues.pick_random())
	elif first_effect.magnitude < 0 && second_effect.magnitude < 0:
		character.addiction += get_addiction_change()
		say(character.close_call_dialogues.pick_random())
	slot_effect(first_effect, true)
	slot_effect(second_effect, true)
	gamble_ended.emit()

func big_miss() -> void:
	change_addiction(get_addiction_change() * 2)
	say(character.close_loss_dialogues.pick_random())
func big_win() -> void:
	change_addiction(get_addiction_change() * 3)
	say(character.total_win_dialogues.pick_random())
func big_loss() -> void:
	change_addiction(-get_addiction_change() * 3)
	say(character.total_loss_dialogues.pick_random())

func nothing() -> void:
	change_addiction(-get_addiction_change() * 0.5)
	say(character.nothing_dialogues.pick_random())
func good_effect() -> void:
	change_addiction(get_addiction_change() * 0.25)
func bad_effect() -> void:
	change_addiction(-get_addiction_change() * 0.25)
