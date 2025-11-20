class_name PlayerStateLaser
extends PlayerState

var start_laser: bool

func _enter_tree() -> void :
	player.laser.position = Vector2(40,-35) if player.heading == 1 else Vector2(-40, -35)
	player.is_defend = true
	player.is_laser = true
	player.velocity = Vector2(player.run_speed * 1.3 * - player.heading, 0)
	player.laser.visible = true
	player.laser.duration = 99
	player.can_recover_energy = false
	player.laser.target_position.x = player.heading
	player.laser.max_length = 9999
	player.laser.laser_width = 100
	animation.play("laser")
	FreezeManager.frame_freeze(0.2, 0.3)
	animation.animation_finished.connect(on_ani_finished.bind())




func _process(delta: float) -> void :
	if start_laser:
		if player.current_energy > 0 && Input.is_action_pressed("kick"):
			player.current_energy -= delta * 7
		else:
			player.laser.disappear()
			await get_tree().create_timer(0.15).timeout
			transfrom_state(Player.State.HURT)


func on_ani_finished(ani_name: StringName) -> void :
	if ani_name == "laser":
		player.velocity = Vector2.ZERO
		player.laser.set_is_casting(true)
		start_laser = true
		player.camera_2d.shake(2)
		MusicPlayer.play_sfx("Laser")


func _exit_tree() -> void :
	player.camera_2d.shake(2)
	player.laser.visible = false
	player.is_laser = false
	player.is_defend = false
	player.can_recover_energy = true
