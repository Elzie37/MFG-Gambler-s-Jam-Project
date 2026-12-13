extends CanvasLayer

signal chosen

var waiting_for_tiple_dmg_down: bool = false

var cur_entity: Entity
var can_choose: bool = false

@onready var entity_name: Label = %EntityName
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var slot_scroller_1: PanelContainer = %SlotScroller1
@onready var slot_scroller_2: PanelContainer = %SlotScroller2
@onready var slot_scroller_3: PanelContainer = %SlotScroller3
@onready var unchosen_sound: AudioStreamPlayer = %UnchosenSound
@onready var good_sound: AudioStreamPlayer = %GoodSound
@onready var bad_sound: AudioStreamPlayer = %BadSound
@onready var big_win_sound: AudioStreamPlayer = %BigWinSound
@onready var big_loss_sound: AudioStreamPlayer = %BigLossSound
@onready var nothing_sound: AudioStreamPlayer = %NothingSound
@onready var bust_sound: AudioStreamPlayer = %BustSound
@onready var all_scrollers: HBoxContainer = %AllScrollers

func entity_gambles(entity: Entity) -> void:
	animation_player.play("toggle_lever")
	cur_entity = entity
	entity_name.text = entity.character.char_name + " is gambling..."
	if slot_scroller_1.check_all_used():
		print("Should probably test resets")
		reset_all()

func reset_all() -> void:
	slot_scroller_1.reset_all()
	slot_scroller_2.reset_all()
	slot_scroller_3.reset_all()

func save() -> void:
	slot_scroller_1.save()
	slot_scroller_2.save()
	slot_scroller_3.save()

func reload() -> void:
	slot_scroller_1.reload()
	slot_scroller_2.reload()
	slot_scroller_3.reload()

func _on_yes_button_pressed() -> void:
	if!can_choose:
		return
	if !(slot_scroller_1.get_selected_slot() && slot_scroller_2.get_selected_slot() && slot_scroller_3.get_selected_slot()):
		entity_name.text = "Error: All selected slots must be centered."
		entity_name.modulate = Color.YELLOW
		unchosen_sound.play()
		await get_tree().create_timer(3).timeout
		entity_name.text = cur_entity.character.char_name + " is gambling..."
		entity_name.modulate = Color.WHITE
		return
	
	var effect1: BuffEffect = slot_scroller_1.get_selected_slot().buff
	var effect2: BuffEffect = slot_scroller_2.get_selected_slot().buff
	var effect3: BuffEffect = slot_scroller_3.get_selected_slot().buff
	
	if waiting_for_tiple_dmg_down:
		if effect1.effect != Entity.actions.ATTACK || effect2.effect != Entity.actions.ATTACK ||  effect3.effect != Entity.actions.ATTACK || effect1.magnitude >= 0 || effect2.magnitude >= 0 ||  effect3.magnitude >= 0:
			entity_name.text = "Choose 3 damage debuffs"
			entity_name.modulate = Color.YELLOW
			unchosen_sound.play()
			await get_tree().create_timer(3).timeout
			entity_name.text = cur_entity.character.char_name + " is gambling..."
			entity_name.modulate = Color.WHITE
			return

	if effect1.used || effect2.used || effect3.used:
		entity_name.text = "Error: Cannot pick already used slots"
		entity_name.modulate = Color.YELLOW
		unchosen_sound.play()
		await get_tree().create_timer(3).timeout
		entity_name.text = cur_entity.character.char_name + " is gambling..."
		entity_name.modulate = Color.WHITE
		return
	
	animation_player.play("toggle_lever", -1, -1.0, true)
	can_choose = false
	entity_name.text = ""
	chosen.emit()
	
	#effect1
	slot_scroller_1.get_selected_slot().highlight(true)
	match effect1.effect:
		Entity.actions.BUST:
			bust_sound.play()
			slot_scroller_1.get_selected_slot().set_used(true)
			slot_scroller_2.get_selected_slot().set_used(true)
			slot_scroller_3.get_selected_slot().set_used(true)
			cur_entity.bustOn1()
			return
		Entity.actions.NOTHING:
			nothing_sound.play()
			cur_entity.nothing()
		_:
			if effect1.magnitude > 0:
				good_sound.play()
				cur_entity.good_effect()
			else:
				bad_sound.play()
				cur_entity.bad_effect()
			cur_entity.slot_effect(effect1)
	
	await get_tree().create_timer(1.25).timeout
	slot_scroller_1.get_selected_slot().highlight(false)
	slot_scroller_1.get_selected_slot().set_used(true)
	slot_scroller_2.get_selected_slot().highlight(true)
	
	#effect2
	match effect2.effect:
		Entity.actions.BUST:
			bust_sound.play()
			slot_scroller_2.get_selected_slot().set_used(true)
			slot_scroller_3.get_selected_slot().set_used(true)
			cur_entity.bustOn2(effect1)
			return
		Entity.actions.NOTHING:
			nothing_sound.play()
			cur_entity.nothing()
		_:
			if effect2.magnitude > 0:
				good_sound.play()
				cur_entity.good_effect()
			else:
				bad_sound.play()
				cur_entity.bad_effect()
			cur_entity.slot_effect(effect2)
	
	await get_tree().create_timer(1.25).timeout
	slot_scroller_2.get_selected_slot().highlight(false)
	slot_scroller_2.get_selected_slot().set_used(true)
	slot_scroller_3.get_selected_slot().highlight(true)
	
	#effect3
	match effect3.effect:
		Entity.actions.BUST:
			bust_sound.play()
			cur_entity.bustOn3(effect1, effect2)
			slot_scroller_2.get_selected_slot().set_used(true)
			return
		Entity.actions.NOTHING:
			nothing_sound.play()
			cur_entity.nothing()
		_:
			if effect3.magnitude > 0:
				good_sound.play()
				cur_entity.good_effect()
			else:
				bad_sound.play()
				cur_entity.bad_effect()
			cur_entity.slot_effect(effect3)
	
	await get_tree().create_timer(1.25).timeout
	slot_scroller_3.get_selected_slot().highlight(false)
	slot_scroller_3.get_selected_slot().set_used(true)
	
	#Check big win/loss -- TODO: Check close win/loss
	if effect1.effect == effect2.effect && (effect1.magnitude > 0) == (effect2.magnitude > 0):
		if effect1.effect == effect3.effect && (effect1.magnitude > 0) == (effect3.magnitude > 0):
			await triple_bonus(effect1.effect, effect1.magnitude > 0)
		else:
			cur_entity.big_miss()
	cur_entity.gamble_ended.emit()

func triple_bonus(effect: Entity.actions, pos: bool) -> void:
	if effect == Entity.actions.NOTHING:
		cur_entity.change_addiction(-999999)
		return
	
	if pos:
		if effect != Entity.actions.BUST && effect != Entity.actions.NOTHING && ((effect != Entity.actions.SPECIAL || cur_entity.character.can_use_special && (cur_entity.character.cur_special_uses > 0 || cur_entity.character.infinite_specials))):
			cur_entity.pick_action(effect)
		match effect:
			Entity.actions.ATTACK:
				cur_entity.instakill = true
			Entity.actions.BLOCK:
				cur_entity.make_invulnerable(true)
			Entity.actions.HEAL:
				cur_entity.change_hp(cur_entity.max_hp)
			Entity.actions.SPECIAL:
				cur_entity.character.infinite_specials = true
		cur_entity.big_win()
		big_win_sound.play()
		await big_win_sound.finished
	else:
		match effect:
			Entity.actions.ATTACK:
				cur_entity.stun()
			Entity.actions.BLOCK:
				cur_entity.incoming_damage_mult += 1.0
			Entity.actions.HEAL:
				cur_entity.healing_mult = 0.0
				cur_entity.gamble_cost_mult += 1
			Entity.actions.SPECIAL:
				cur_entity.character.can_use_special = false
		cur_entity.big_loss()
		big_loss_sound.play()
		await big_loss_sound.finished
