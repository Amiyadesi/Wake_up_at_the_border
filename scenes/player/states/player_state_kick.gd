class_name PlayerStateKick
extends PlayerState

const DURATION: = 600
const MAX_COMBO: = 2

var time_start_attack: int
var combo_index: = 1
var is_animation_finished: = false



func _enter_tree() -> void :
    _start_attack()

func _process(delta: float) -> void :
    player.velocity.x = move_toward(player.velocity.x, 0, player.friction * delta * 30)
    change_animation_finished()

    if is_animation_finished:
        if Input.is_action_pressed("kick"):
            _continue_combo()
        elif Time.get_ticks_msec() - time_start_attack > DURATION:
            _end_attack()


func change_animation_finished() -> void :
    await animation.animation_finished
    is_animation_finished = true
    change_animation_finished()





func _start_attack() -> void :
    animation.play("kick_1")
    FreezeManager.frame_freeze(0.2, 0.1)
    time_start_attack = Time.get_ticks_msec()
    MusicPlayer.play_sfx("Air")
    if attack_component.is_useful_attack:
        player.current_energy += 1





func _continue_combo() -> void :
    combo_index += 1
    if combo_index > MAX_COMBO:
        _end_attack()
        return

    animation.play("kick_%s" % [combo_index])
    MusicPlayer.play_sfx("Air")
    FreezeManager.frame_freeze(0.2, 0.1)
    time_start_attack = Time.get_ticks_msec()
    is_animation_finished = false
    if attack_component.is_useful_attack:
        player.current_energy += 1



func _input(event: InputEvent) -> void :
    if event.is_action_pressed("ui_down") && player.current_energy > 1:
        player.current_energy -= 1
        transfrom_state(Player.State.DEFEND)
    elif event.is_action_pressed("interact"):
        transfrom_state(Player.State.ATTACK)
    elif player.can_dash && Input.is_action_just_pressed("kick") && (Input.is_action_pressed("ui_right") || Input.is_action_pressed("ui_left")) && player.current_energy > 2:
        transfrom_state(Player.State.DASH)



func _end_attack() -> void :
    transfrom_state(Player.State.MOVE)
