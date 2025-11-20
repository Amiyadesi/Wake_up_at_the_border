




class_name NpcStateHurt
extends NpcState




var direction: Vector2i


func _enter_tree() -> void :


    MusicPlayer.play_sfx("Hit")
    direction = sign(npc.global_position - npc_data.target.global_position)
    npc.velocity = Vector2(npc.knock_back * direction.x, -100)
    npc.body.scale.x = npc.current_scale * - direction.x
    if npc.health.is_hp_zero():
        animation.play("death")
        npc.can_get_hurt = false
        if npc.type == BaseEnemy.Type.Enemy:
            GameEvents.enemy_death.emit(npc)

    else:
        animation.play("hurt")



func _process(delta: float) -> void :
    npc.velocity.x = lerpf(npc.velocity.x, 0, delta * 2)

    await animation.animation_finished


    npc.velocity = Vector2.ZERO

    npc.heading = - direction.x
    npc.body.scale.x = npc.current_scale * - direction.x


    if npc.health.is_hp_zero():
        set_process(false)



    else:
        if npc.is_fly:
            transfrom_state(BaseEnemy.State.AIR_MOVE, npc_data)
        else:
            transfrom_state(BaseEnemy.State.ATTACK, npc_data)
