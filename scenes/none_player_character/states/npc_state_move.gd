
class_name NpcStateMove
extends NpcState


var rand_change: bool = false

func _enter_tree() -> void :

    player_detect_area.body_entered.connect(on_detect_player.bind())
    set_rand_change()

func _physics_process(delta: float) -> void :

    ray_cast_detect()
    set_move_animation(delta)


    if npc.velocity.y != 0:
        transfrom_state(BaseEnemy.State.AIR)

func ray_cast_detect() -> void :



    if ( not floor_ray_cast.is_colliding()) || rand_change || wall_ray_cast.is_colliding():

        npc.velocity.x = 0


        npc.heading = - npc.heading

        rand_change = false

        set_physics_process(false)
        npc.velocity = Vector2.ZERO
        animation.play("idle")
        await get_tree().create_timer(randf_range(1.0, 2.0)).timeout
        set_physics_process(true)




func on_detect_player(player: Player) -> void :


    transfrom_state(BaseEnemy.State.ATTACK, NpcData.build().add_player(player))

func set_rand_change() -> void :


    if !rand_change:

        var random_value = randf_range(0, 1)

        rand_change = true if random_value > 0.9 else false

        if get_tree() != null:
            await get_tree().create_timer(5).timeout

        set_rand_change()


func set_move_animation(delta: float) -> void :


    if npc.heading > 0:
        npc.velocity.x = clampf(npc.velocity.x + npc.walk_speed * delta * npc.heading, 0, npc.heading * npc.walk_speed)

    elif npc.heading < 0:
        npc.velocity.x = clampf(npc.velocity.x + npc.walk_speed * delta * npc.heading, npc.heading * npc.walk_speed, 0)


    if abs(npc.velocity.x) < 3:
        animation.play("idle")

    elif npc.velocity.x != 0:
        animation.play("move")
