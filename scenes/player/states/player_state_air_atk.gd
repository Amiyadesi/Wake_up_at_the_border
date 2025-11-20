class_name PlayerStateAirAtk
extends PlayerState

const DURATION: = 600
const MAX_COMBO: = 2

var time_start_attack: int
var combo_index: = 1
var is_animation_finished: = false



func _enter_tree() -> void :
    player.can_recover_energy = false
    player.apply_gravity = false
    player.velocity.y = 0
    _start_attack()

func _process(delta: float) -> void :
    player.velocity.x = move_toward(player.velocity.x, 0, player.friction * delta * 30)
    change_animation_finished()

    if is_animation_finished:
        if Input.is_action_pressed("ui_down") && Input.is_action_just_pressed("interact"):
            transfrom_state(Player.State.AIR_LAND_ATK)
        elif player.can_dash && Input.is_action_just_pressed("kick") && (Input.is_action_pressed("ui_right") || Input.is_action_pressed("ui_left")) && player.current_energy > 2:
            transfrom_state(Player.State.DASH)
        elif Input.is_action_pressed("interact"):
            _continue_combo()
        elif Time.get_ticks_msec() - time_start_attack > DURATION:
            _end_attack()


func change_animation_finished() -> void :
    await animation.animation_finished
    is_animation_finished = true
    change_animation_finished()





func _start_attack() -> void :
    animation.play("air_atk_1")
    FreezeManager.frame_freeze(0.2, 0.1)
    time_start_attack = Time.get_ticks_msec()
    MusicPlayer.play_sfx("Attack")
    if attack_component.is_useful_attack:
        player.current_energy += 1





func _continue_combo() -> void :
    combo_index += 1
    if combo_index > MAX_COMBO:
        _end_attack()
        return

    animation.play("air_atk_%s" % [combo_index])
    MusicPlayer.play_sfx("Attack")
    FreezeManager.frame_freeze(0.2, 0.1)
    time_start_attack = Time.get_ticks_msec()
    is_animation_finished = false
    if attack_component.is_useful_attack:
        player.current_energy += 1







func _end_attack() -> void :
    player.can_recover_energy = true
    player.apply_gravity = true
    transfrom_state(Player.State.AIR, PlayerData.build().change_double_jump())
