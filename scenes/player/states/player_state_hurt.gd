
class_name PlayerStateHurt
extends PlayerState



var direction: Vector2i

func _enter_tree() -> void :
	if player.has_summon:
		player.summon.play("lose_summon")
	player.camera_2d.shake(0)
	player.is_defend = false
	player.can_recover_energy = false
	_apply_knockback()
	_play_hurt_animation()

func _process(_delta: float) -> void :
	set_process(false)
	await animation.animation_finished
	_handle_state_transition()

func _exit_tree() -> void :
	player.can_move = true
	player.has_summon = false
	player.can_recover_energy = true


func _apply_knockback() -> void :
	if player_data.target != null:
		direction = sign(player.global_position - player_data.target.global_position)
		player.velocity = Vector2(player.knock_back * direction.x, -100)






func _play_hurt_animation() -> void :
	if health_component.is_hp_zero():
		animation.play("death")
		MusicPlayer.play_sfx("Die")
		health_component.can_recover_hp = false
		FreezeManager.frame_freeze(0, 0.1)
	else:
		animation.play("hurt")
		MusicPlayer.play_sfx("Damaged")
		FreezeManager.frame_freeze(0.3, 0.15)



func _handle_state_transition() -> void :
	player.velocity = Vector2.ZERO
	if health_component.is_hp_zero():

		_handle_death()
		return
	transfrom_state(Player.State.MOVE)


func _handle_death() -> void :
	await get_tree().create_timer(0.5).timeout
	if Global.current_stage != "stage_5" && Global.current_stage != "stage_0":
		GlobalSave.load_game()
	else:
		GameEvents.player_death.emit()


func set_heading() -> void :
	if player.velocity.x > 0:
		player.heading = 1
	elif player.velocity.x < 0:
		player.heading = -1
