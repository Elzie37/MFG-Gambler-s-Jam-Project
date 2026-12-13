class_name Character
extends Resource

enum Specials {SPHINX, SLIME, CACTUS, PLAYER}

@export var char_name: String = "Name"
var portrait: Panel
@export var self_mod: Color = Color.WHITE

@export var initial_addiction: float = 4.0
var addiction: float = initial_addiction

@export var special: Specials
@export var max_special_uses: int = 3
@export var can_use_special: bool = true
var cur_special_uses: int = max_special_uses
var infinite_specials: bool = false

var addiction_change_mult: float = 1.0
var gamble_cost_mult: float = 1.0

@export var action_order: Array[Entity.actions]
var action_index: int = 0

var saved_addiction: float
var saved_hp: int
var saved_special_uses: int
var saved_can_special: bool
var saved_action_index: int 
var saved_intent: Entity.actions
var saved_dmg_mod: int
var saved_incoming_dmg: float
var saved_instakill: bool
var saved_block: int
var saved_invulnerable: bool
var saved_healing_mult: float
var saved_shield: int


func get_next_action() -> Entity.actions:
	var action: Entity.actions =  action_order[action_index]
	if action == Entity.actions.SPECIAL && (cur_special_uses <= 0 && !infinite_specials || !can_use_special):
		action = Entity.actions.ATTACK
	action_index += 1
	action_index %= action_order.size()
	return action

func save(entity: Entity) -> void:
	saved_addiction = addiction
	saved_hp = entity.cur_hp
	saved_special_uses = cur_special_uses
	saved_can_special = can_use_special
	saved_action_index = action_index
	saved_intent = entity.intention
	saved_dmg_mod = entity.damage_mod
	saved_incoming_dmg = entity.incoming_damage_mult
	saved_instakill = entity.instakill
	saved_block = entity.block
	saved_invulnerable = entity.invulnerable
	saved_healing_mult = entity.healing_mult
	saved_shield = entity.cur_shield

func reload(entity: Entity) -> void:
	addiction = saved_addiction
	entity.change_hp(saved_hp - entity.cur_hp)
	cur_special_uses = saved_special_uses
	can_use_special = saved_can_special
	action_index = saved_action_index
	entity.pick_action(saved_intent)
	entity.damage_mod = saved_dmg_mod
	entity.incoming_damage_mult = saved_incoming_dmg
	entity.instakill = saved_instakill
	entity.block = saved_block
	entity.invulnerable = saved_invulnerable
	entity.healing_mult = saved_healing_mult
	entity.cur_shield = saved_shield 

func use_special(user: Entity, target: Entity) -> void:
	if !infinite_specials:
		user.change_SP(-1)
	match special:
		Specials.SPHINX:
			user.say("Special skill: Swaps addiction.")
			user.attack()
			await user.get_tree().create_timer(user.body.animation_player.get_animation("attack").length * 0.5).timeout
			var temp_addiction: float = target.character.addiction
			target.change_addiction(addiction - target.character.addiction)
			user.change_addiction(temp_addiction - addiction)
		Specials.SLIME:
			user.say("Special skill: Damage and shielding.")
			await user.basic_attack()
			user.change_shield(user.get_block())
		Specials.CACTUS:
			user.say("Special skill: Bonus damage.")
			user.damage_mod += 5
			await user.basic_attack()
			user.damage_mod -= 5
		Specials.PLAYER:
			user.say("Special skill: Damage, shielding, and healing.")
			user.damage_mod -= 3
			await user.basic_attack()
			user.damage_mod += 3
			user.change_hp(user.get_healing() * 0.7)
			user.change_block(user.get_block() * 0.7)
	

const gamble_dialogues: Array[String] = ["Feeling lucky!", "Must... gamble...", "I'll try my luck.", "Let's go gambling!", "This's the one, I can feel it..."]
const hurt_dialogues: Array[String] = ["Ouch.", "Ow.", "Oof!", "Ugh!", "Argh!"]
const total_loss_dialogues: Array[String] = ["Aw, dang it.", "Aw, dang it!", "*Sigh*", "Womp-womp.", "Is this thing rigged...?", "NOOOO!"]
const total_win_dialogues: Array[String] = ["YES!", "LET'S GO!!!", "Jackpot!", "Hooray!", "I'm on a winning streak!", "Yay!", "A big win!", "NEVER STOP GAMBLING!"]
const close_loss_dialogues: Array[String] = ["Next one, for sure.", "I was so close...!", "Next time's the charm...", "Almost won big...", "Aw, dang it.", "So close!"]
const close_call_dialogues: Array[String] = ["Phew!", "That was a close one!", "Hah...", "Luck must be on my side!", "That was a close call!", "I avoided a bad one..."]
const nothing_dialogues: Array[String] = ["Nothing?! Really?", "*Sigh*", "Disappointing...", "How boring.", "Ugh, it's nothing.", "*Sigh* Nothing happened."]
