class_name DeathGod
extends BaseEnemy

const Canying: = preload("res://components/canying_2.tscn")
const SUMMON: = preload("res://scenes/none_player_character/Boss/boss_attack/summon.tscn")

@onready var attack: Attack = %Attack
@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var health_progress_bar: TextureProgressBar = $CanvasLayer / TextureProgressBar
@onready var npc_sprite: Sprite2D = $Body / NpcSprite
@onready var summon_point: Node2D = $Body / SummonPoint

var player: Player
var is_death: bool = false
var is_start: bool = false
var is_attack: bool = false
var is_skill: bool


func _ready() -> void :
	_initialize_bar()
	initialize()
	player = Global.player
	current_scale = body.scale.x
	await animation.animation_finished

	Global.camera.shake(3)


func attack_1() -> void :
	var tween = create_tween()
	if body.scale.x > 0:
		tween.tween_property(self, "global_position", player.global_position - Vector2(100, 0), randf_range(0.15, 0.17))
	else:
		tween.tween_property(self, "global_position", player.global_position + Vector2(100, 0), randf_range(0.15, 0.17))

func attack_3() -> void :
	var summon = SUMMON.instantiate()
	summon.global_position = summon_point.global_position
	get_parent().call_deferred("add_child", summon)

func loop_attack_3() -> void :
	var summon = SUMMON.instantiate()
	summon.global_position = global_position
	get_parent().call_deferred("add_child", summon)
	await get_tree().create_timer(10).timeout
	loop_attack_3()



func get_hurt(current_atk: float, _sourcer: Node2D, _number: int) -> void :
	if is_start:
		if can_get_hurt && randf_range(0, 1) < 0.7 && !is_death:
			can_get_hurt = false
			time_since_last_hurt = Time.get_ticks_msec()
			animation.play("hurt")
			MusicPlayer.play_sfx("Hit")
			health.change_hp( - current_atk)
			start_blink()
		elif !is_skill && !is_death:
			animation.play("skill")
			is_skill = true
		elif health.is_hp_zero() && !is_death:
			is_death = true
			animation.play("death")
			health.can_recover_hp = false
			health.current_hp = 0
			set_process(false)
			if current_state_node != null:
				current_state_node.queue_free()
			GameEvents.boss_death.emit()


func _process(delta: float) -> void :
	super ._process(delta)
	updata_bar()


func after_start() -> void :
	switch_state(State.SPECIAL, NpcData.build().add_player(Global.player))
	is_start = true

func _initialize_bar() -> void :
	health_progress_bar.max_value = health.max_hp
	health_progress_bar.value = health.max_hp



func create_canying() -> void :
	if is_attack:
		var c = Canying.instantiate()
		c.scale = body.scale
		c.global_position = global_position - Vector2(0, 21)
		var properties: = [
			"texture", 
			"hframes", 
			"vframes", 
			"frame", 
		]

		for i in properties:
			c.set(i, npc_sprite.get(i))

		get_parent().add_child(c)

func _input(event: InputEvent) -> void :
	if event.is_action_pressed("5"):
		animation.play("start")

func set_heading() -> void :
	if !is_attack:
		var direction: = (player.global_position - global_position).normalized()
		if direction.x > 0:
			body.scale.x = current_scale
		else:
			body.scale.x = - current_scale

func initialize() -> void :
	animation_player = animation

func updata_bar() -> void :
	health_progress_bar.value = health.current_hp

func change_is_attack(bo: bool = true) -> void :
	if bo:
		is_attack = !is_attack
	else:
		is_attack = bo

func set_firction(_delta: float) -> void :
	pass




func _on_animation_player_animation_finished(anim_name: StringName) -> void :
	if anim_name == "skill":
		await get_tree().create_timer(0.5).timeout
		is_skill = false
