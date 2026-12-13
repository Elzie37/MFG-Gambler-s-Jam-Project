class_name Dialogue
extends PanelContainer

#dialogue signals
signal start_battle
signal start_turns
signal show_slot_machine
signal oozey_attack
signal slimey_attack
signal wait_for_attack_down
signal slimey_turn
signal finish_game

var cur_speaker: Character
var cur_convo: int = 0
var cur_index: int = 0
var cur_text: String

var tween: Tween
var tweening: bool = false
var animating: bool = false

var player: Character = preload("res://entities/characters/player_character.tres")
var tutorial: Character = preload("res://entities/characters/tutorial.tres")
var slimey: Character = preload("res://entities/characters/slimey.tres")
var oozey: Character = preload("res://entities/characters/oozey.tres")
var slimier: Character = preload("res://entities/characters/slimier.tres")
var sphinx: Character = preload("res://entities/characters/zombie_sphinx.tres")
var cactus: Character = preload("res://entities/characters/cactus.tres")
var slimiest: Character = preload("res://entities/characters/slimiest.tres")


#Dialogue[wave#][start/end#][segment##]
@onready var dialogue10: Array[Callable] = [
	say.bind(slimey, "Uh-oh. Is that a human coming this way?"),
	say.bind(player, "I am indeed a human. Not just any human, but the fated hero foretold by the prophecy!"),
	say.bind(slimey, "*Sigh* Ugh, why do you humans keep wandering into the Monster Kingdom? Don't you know that it's our job to exterminate humans?"),
	say.bind(oozey, "Wait, I thought our job was to sit around here and gamble!"),
	show_slot_machine.emit,
	say.bind(slimey, "That's... not our job. We don't get paid for that. That's just a thing that we do."),
	say.bind(player, "I have journeyed here to fulfill my destiny of vanquishing the Monster King!"),
	say.bind(slimey, "Welp, I guess that means we have to fight. *Grumble* I hate my job; I wish I could just gamble all day..."),
	say.bind(oozey, "Aw, cheer up, Slimey. At least this one looks really weak."),
	oozey_attack.emit,
	say.bind(player, "I… *wheeze* am going to defeat you… Destiny is on my side!"),
	say.bind(oozey, "See? It stands no chance against our strength! And we can go gambling after this… Or during this."),
	slimey_attack.emit,
	say.bind(tutorial, "Sometimes, enemies or the Hero decide to spend HP to spin the slot machine to gain buffs or debuffs that last for one turn."),
	say.bind(tutorial, "These can increase/decrease their damage dealt, shield gained, or healing efficiency for that turn"),
	say.bind(tutorial, "Little do these slimes know, but Destiny (you) really is on the Hero's side. You control the outcome of the slot machine"),
	say.bind(tutorial, "Every round, NPCs broadcast their intentions to attack (like Slimey), gain extra shield (like Oozey), heal (like the Hero), or use a special skill."),
	say.bind(tutorial, "The Hero doesn't have enough HP to survive Slimey's incoming attack!"),
	say.bind(tutorial, "Since you control the slot machine, you can scroll to 3 debuffs to decrease her damage and press the green button to confirm."),
	wait_for_attack_down.emit,
	say.bind(tutorial, "Once you choose a slot for the slot machine, you can't use it again until every slot has been used once."),
	say.bind(tutorial, "Matching  effects of the same kind applies a bonus effect. Matching 3 ATK debuffs causes the NPC to skip their action for the turn."),
	say.bind(tutorial, "The results of the slot machine can affect NPC's addiction levels, changing their likelihood of using the slot machine again next turn."),
	say.bind(tutorial, "You can click the info button in the top-right corner to open/close a list of information on bonus effects and what conditions cause addiction levels to change."),
	say.bind(tutorial, "That's all you need to know to finish this battle. Keep the Hero alive!"),
	slimey_turn.emit
	]

@onready var dialogue20: Array[Callable] = [
	say.bind(sphinx, "Halt! You who would slay the Monster King! Before you can pass, you must answer my three riddles."),
	say.bind(sphinx, "First: Why am I so ugly?"),
	say.bind(player, "... ... ... ...I have no idea."),
	say.bind(sphinx, "Yeah, me neither. *Sigh* Ever since I died and was revived as a zombie, I have no idea where my brain has been. My riddles used to be much better than this."),
	say.bind(sphinx, "Anyways, next question: Uh.... uhmmm... uh.... Hold on, I'm thinking..."),
	say.bind(slimier, "I have a question."),
	say.bind(sphinx, "Alright, ask away!"),
	say.bind(slimier, "Are you the one who killed Slimey?"),
	say.bind(player, "Yeah."),
	say.bind(slimier, "*SOB* How could you, you evil creature! She was my sister! *Cries*"),
	say.bind(player, "Oh oops sorry about that"),
	say.bind(sphinx, "Uhhhh, things are getting a little intense in here. Okay, third question! What percent of gambling addicts quit right before they win big?"),
	say.bind(player, "Oh, this is easy. 99%!"),
	say.bind(sphinx, "THAT'S RIGHT! 99% OF GAMBLERS QUIT JUST BEFORE THEY WIN BIG!!!! NEVER GIVE UP NEVER SURRENDER NEVER STOP GAMBLING!!!"),
	say.bind(sphinx, "*Ahem* Excuse me. Okay, since you answered that question right, you can pass!"),
	say.bind(slimier, "No you can't! *Sob* I will defeat you right here and now, Hero, to avenge Slimey!"),
	say.bind(slimier, "You stand no chance against the special abilities of me, the Zombie Sphinx, and that random cactus over there."),
	say.bind(tutorial, "Some enemies have unique skills that they can use a limited number of times per battle by consuming skill points (SP)."),
	say.bind(tutorial, "Of course, the slot machine can also be used to make them gain or lose SP"),
	say.bind(tutorial, "The sphinx's skill swaps its addiction with the Hero's. Slimier's skill deals damage and gains shield at the same time. The Cactus's skill just deals extra damage."),
	say.bind(tutorial, "The Hero has a skill too; they gain a small amount of shield, recover a small amount of health, and deal a small amount of damage."),
	say.bind(tutorial, "(TBH I'm running out of time and too sleepy to playtest any of this. Honestly, just go play some other game. As long as nobody plays past here, it's basically Schrodinger's bug-free code.)"),
	say.bind(cactus, "..............."),
	say.bind(player, "Wait, why IS there a random cactus over there?"),
	say.bind(sphinx, "Oohhhh, good question. I'll have to use that one next time a human comes to try and slay the Monster King."),
	say.bind(slimier, "Enough talking; let's get to fighting this loser!"),
	end_dialogue
]
var dialogue30: Array[Callable] = [
	say.bind(player, "I've traveled all this way into the Monster Kingdom... and all I find is just another slime?"),
	say.bind(slimiest, "\"Just another slime\"? How dare you! You shoud show respect to I, Slimiest, the slimiest slime and strongest of the monsters! I am the master of the balance between life and death, for I have mastered the art of necromancy!"),
	say.bind(player, "Oh. Cool."),
	say.bind("You see, I was originally planning to revive all of my subjects which you have killed, and have you fight them again as revenge for killing my siblings, Slimey and Slimier. But..."),
	say.bind(player, "You've decided to choose forgiveness?"),
	say.bind(slimiest, "Something like that. Mostly because the developer is too lazy to impement another fight. That bum couldn't even be bothered to playtest the last one."),
	say.bind(player, "\'Developer\"? What are you talking about?"),
	say.bind(slimiest, "Oh, don't worry about it. Let's just cut this thing short and say that we all live happily ever after or something idk I'm way too tired for this. It's almost 3am."),
	finish_game.emit
]

@onready var all_dialogues: Dictionary[int, Array] = {10 : dialogue10, 20 : dialogue20, 30: dialogue30}

@onready var name_label: Label = %Name
@onready var dialogue: Label = %Dialogue

func _ready() -> void:
	player.portrait = %PlayerHead
	slimey.portrait = %SlimeBody
	oozey.portrait = %SlimeBody
	slimier.portrait = %SlimeBody
	sphinx.portrait = %SphinxHead
	cactus.portrait = %Cactus

func say(speaker: Character, lines: String) -> void:
	if cur_speaker && cur_speaker.portrait:
		cur_speaker.portrait.hide()
	dialogue.show()
	cur_speaker = speaker
	if cur_speaker.portrait:
		cur_speaker.portrait.show()
		cur_speaker.portrait.self_modulate = cur_speaker.self_mod
	name_label.text = cur_speaker.char_name
	cur_text = lines
	dialogue.text = ""
	start_tween(lines)

func end_dialogue() -> void:
	player.can_use_special = true
	start_battle.emit()
	start_turns.emit()

func start_tween(text: String) -> void:
	tweening = true
	tween = create_tween()
	await tween.tween_property(dialogue, "text", text, text.length() / 35.0).finished
	end_tween()

func end_tween() -> void:
	if tween:
		tween.kill()
		tweening = false

func _input(event: InputEvent) -> void:
	if !visible || animating:
		return
	if event.is_action_pressed("advance_dialogue"):
		if tweening:
			end_tween()
			dialogue.text = cur_text
		else:
			advance_dialogue()

func advance_dialogue() -> void:
	cur_index += 1
	if cur_index < all_dialogues[cur_convo].size():
		all_dialogues[cur_convo][cur_index].call()
