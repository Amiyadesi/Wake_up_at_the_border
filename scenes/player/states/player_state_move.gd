

class_name PlayerStateMove
extends PlayerState

const DURATION: float = 120


var target: Node2D = null

var no_npc: = true

var is_in_air: = false
var is_move: = false

var time_since_jump: float

func _enter_tree() -> void :
	player.apply_gravity = true
	player.can_be_hurt = true

	interact_area.body_entered.connect(_on_interact_area_entered.bind())
	interact_area.area_entered.connect(_on_interact_area_entered.bind())
	interact_area.body_exited.connect(_on_interact_area_exited.bind())
	interact_area.area_exited.connect(_on_interact_area_exited.bind())

	animation.play("idle")


func _process(delta: float) -> void :
	_update_animation()
	if player.can_move && !player.has_summon:
		if abs(player.velocity.x) > 2 && !is_move:
			is_move = true
			MusicPlayer.play_sfx("Move")
		elif abs(player.velocity.x) < 2 && is_move:
			is_move = false
			MusicPlayer.stop_sfx("Move")

		_handle_movement_input(delta)

		if player.velocity.y != 0:
			if Time.get_ticks_msec() - time_since_jump > DURATION:
				transfrom_state(Player.State.AIR, player_data)
		else:
			time_since_jump = Time.get_ticks_msec()
	else:
		player.velocity = Vector2.ZERO
		MusicPlayer.stop_sfx("Move")
		if Input.is_action_just_pressed("ui_down") && player.current_energy > 5 && player.has_summon:
			player.current_energy -= 5
			player.summon.play("lose_summon")
			player.has_summon = false



func _handle_movement_input(delta: float) -> void :
	set_friction(delta)

	if Input.is_action_just_pressed("ui_up"):
		player.velocity.y = - player.jump_speed
		MusicPlayer.play_sfx("Jump")
		transfrom_state(Player.State.AIR)

	elif player.can_dash && Input.is_action_just_pressed("kick") && (Input.is_action_pressed("ui_right") || Input.is_action_pressed("ui_left")) && player.current_energy > 2:
		transfrom_state(Player.State.DASH)
	elif Input.is_action_just_pressed("interact") && no_npc:
		transfrom_state(Player.State.ATTACK)
	elif Input.is_action_just_pressed("kick") && no_npc:
		transfrom_state(Player.State.KICK)
	elif Input.is_action_just_pressed("ui_down") && player.current_energy > 1 && player.can_defend:
		transfrom_state(Player.State.DEFEND)


func _update_animation() -> void :
	if absf(player.velocity.x) > player.walk_speed:
		animation.play("run")
	elif player.velocity == Vector2.ZERO:
		animation.play("idle")
	elif absf(player.velocity.x) <= player.walk_speed:
		animation.play("walk")


func _on_interact_area_entered(body) -> void :
	if body.is_in_group("NPC") || body.is_in_group("Item"):
		target = body
		no_npc = false



func _on_interact_area_exited(body) -> void :
	if body == target:
		target = null
		no_npc = true


func _input(event: InputEvent) -> void :

	if player.can_move:

		if event.is_action_pressed("interact"):
			if target:

				if target.is_in_group("NPC"):
					player.can_move = false
					animation.play("idle")
					target.action()
					quest_conponent.check_quest_objectives(target.npc_id, "talk_to")

				if target.is_in_group("Item"):
					if quest_conponent.is_item_needed(target.item_id):
						quest_conponent.check_quest_objectives(target.item_id, "collection", target.item_quantity)
						target.free()
						GameEvents.quest_complete.emit()
					else:
						print("Item not needed for any active quest.")

				player.velocity = Vector2.ZERO

	if event.is_action_pressed("quest_menu"):
		quest_manager.show_hide_log()

func _exit_tree() -> void :
	MusicPlayer.stop_sfx("Move")

func set_friction(delta: float) -> void :

	var x_input: float = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")

	var velocity_weight: float = delta * (player.acceleration if x_input else player.friction)

	player.velocity.x = lerpf(player.velocity.x, x_input * player.run_speed, velocity_weight)


	if absf(player.velocity.x) < 2.0:
		player.velocity.x = 0.0
