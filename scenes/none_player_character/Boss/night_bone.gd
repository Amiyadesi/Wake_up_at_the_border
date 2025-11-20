class_name NightBone
extends BaseEnemy

const Canying: = preload("res://components/canying_2.tscn")

@onready var attack: Attack = %Attack
@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var health_progress_bar: TextureProgressBar = $CanvasLayer / TextureProgressBar
@onready var npc_sprite: Sprite2D = %NpcSprite

var player: Player
var is_death: bool = false
var is_attack: bool = false
var is_dash: bool = false


func _ready() -> void :
    _initialize_bar()
    initialize()
    player = Global.player
    current_scale = body.scale.x
    await animation.animation_finished

    Global.camera.shake(3)

func get_hurt(current_atk: float, _sourcer: Node2D, _number: int) -> void :
    if can_get_hurt && !is_death:
        can_get_hurt = false
        time_since_last_hurt = Time.get_ticks_msec()
        animation.play("hurt")
        MusicPlayer.play_sfx("Hit")
        health.change_hp( - current_atk)
        start_blink()
        if current_state_node == null:
            await get_tree().create_timer(0.2).timeout
            switch_state(State.SPECIAL, NpcData.build().add_player(player))
    elif health.is_hp_zero() && !is_death:
        is_death = true
        if current_state_node != null:
            current_state_node.queue_free()
        animation.play("death")
        GameEvents.boss_death.emit()
    elif is_death:
        animation.play("death")


func attack_2() -> void :
    velocity.x = run_speed * body.scale.x
    is_dash = true
    current_state_node.queue_free()
    await get_tree().create_timer(0.2).timeout
    velocity.x = run_speed
    is_dash = false
    switch_state(State.SPECIAL, NpcData.build().add_player(player))


func _process(delta: float) -> void :
    super ._process(delta)
    updata_bar()


func after_start() -> void :
    switch_state(State.SPECIAL, NpcData.build().add_player(Global.player))

func _initialize_bar() -> void :
    health_progress_bar.max_value = health.max_hp
    health_progress_bar.value = health.max_hp



func set_heading() -> void :
    if !is_attack:
        var direction: = (player.global_position - global_position).normalized()
        if direction.x > 0:
            body.scale.x = current_scale
        else:
            body.scale.x = - current_scale


func create_canying() -> void :
    if abs(velocity.x) > run_speed * 1.05:
        var c = Canying.instantiate()
        c.scale = body.scale
        c.global_position = global_position - Vector2(0, 40)
        var properties: = [
            "texture", 
            "hframes", 
            "vframes", 
            "frame", 
        ]

        for i in properties:
            c.set(i, npc_sprite.get(i))

        get_parent().add_child(c)

func _physics_process(_delta: float) -> void :
    if is_dash:
        await get_tree().create_timer(0.05).timeout
        attack.check_attack()




func initialize() -> void :
    animation_player = animation

func updata_bar() -> void :
    health_progress_bar.value = health.current_hp

func change_is_attack(bo: bool = true) -> void :
    if bo:
        is_attack = !is_attack
    else:
        is_attack = bo
