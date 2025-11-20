




class_name NpcStateAttack
extends NpcState


var target: Node2D

var max_index: int
var is_attack: bool = false



var attack_timer: float = 0.0
var can_attack: bool = true
var attack_combo: int = 1



func _enter_tree() -> void :

    target = npc_data.target
    max_index = attack_conpoment.max_atk_index






func _process(delta: float) -> void :
    if not target:
        _switch_to_move()
        return

    attack_timer -= delta

    var distance: float = npc.global_position.distance_squared_to(target.global_position)

    if distance > (npc.attack_range * npc.attack_range) && !is_attack:
        _chase_target(delta)
    else:
        _perform_attack()


func _chase_target(_delta: float) -> void :
    var direction = (target.global_position - npc.global_position).normalized()
    npc.velocity.x = direction.x * npc.run_speed

    if abs(npc.velocity.x) > 0:
        animation.play("move")

    if npc.global_position.distance_to(target.global_position) > npc.chase_range:
        _switch_to_move()



func _perform_attack() -> void :


    if attack_timer <= 0 and can_attack:
        npc.velocity.x = 0

        is_attack = true
        animation.play("attack_" + str(randi_range(1, max_index)))
        attack_timer = npc.attack_colddown
        can_attack = false



        await animation.animation_finished


        attack_combo = (attack_combo % 3) + 1
        is_attack = false
        can_attack = true





func _switch_to_move() -> void :
    transfrom_state(BaseEnemy.State.MOVE)
