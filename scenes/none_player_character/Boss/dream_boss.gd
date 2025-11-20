extends BaseEnemy

const Laser = preload("res://scenes/none_player_character/Boss/boss_attack/laser/laser.tscn")
const BOSSGolem = preload("res://scenes/none_player_character/Boss/boss_golme.tscn")
const NIGHTBONE = preload("res://scenes/none_player_character/Boss/night_bone.tscn")
const DEATHGod = preload("res://scenes/none_player_character/Boss/DeathGod.tscn")

var player: Player
@onready var attack_area: Area2D = $Body / Attack / AttackArea
@onready var health_progress_bar: TextureProgressBar = $CanvasLayer / TextureProgressBar
@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var npc_sprite: Sprite2D = $Body / NpcSprite

var is_miss: bool = false
var is_first_low: bool = false
var is_attack: bool = false
var laser_number: int = 4
var is_death: bool = false
var is_start: bool = true

func _ready() -> void :
	player = Global.player
	initialize()
	current_scale = body.scale.x
	_initialize_bar()
	await animation.animation_finished
	Global.camera.shake(3)
	is_start = false
	



func attack_1() -> void :
	for _body in attack_area.get_overlapping_bodies():
		if _body.has_method("get_hurt"):
			_body.get_hurt(60, self, 10)


func attack_2() -> void :
	for i in range(randi_range(1, laser_number)):
		var laser = Laser.instantiate()
		laser.global_position = player.global_position - Vector2(randf_range(-400, 400), randf_range(800, 1000))
		laser.is_oneshot = true
		get_parent().add_child(laser)
		await get_tree().create_timer(1.8).timeout
		laser.target_position = laser.global_position.direction_to(player.global_position)
		await get_tree().create_timer(0.2).timeout
		laser.set_is_casting(true)


func control_hp() -> void :
	if health.current_hp < 150 && !is_first_low:
		is_attack = false
		is_first_low = true
		health.hp_recover_speed = 40
		miss()
	elif is_first_low && health.current_hp > 600 && is_miss:
		attack_range = 200
		attack_colddown = 2.5
		health.hp_recover_speed = 8
		is_miss = false
		animation.play("out")
		await animation.animation_finished
		switch_state(State.SPECIAL, NpcData.build().add_player(player))


func miss() -> void :
	GameEvents.final_boss_first_low.emit()
	attack_range = 600
	attack_colddown = 4.0
	if current_state_node:
		current_state_node.queue_free()
	var bossgolem = BOSSGolem.instantiate()
	var nightbone = NIGHTBONE.instantiate()
	var deathgod = DEATHGod.instantiate()
	animation.play("miss")
	is_miss = true
	velocity = Vector2.ZERO
	await get_tree().create_timer(0.4).timeout
	bossgolem.global_position = global_position - Vector2(0, 200)
	nightbone.global_position = global_position - Vector2(0, 200)
	deathgod.global_position = global_position - Vector2(0, 200)
	get_parent().call_deferred("add_child", bossgolem)
	get_parent().call_deferred("add_child", nightbone)
	get_parent().call_deferred("add_child", deathgod)
	await get_tree().create_timer(0.1).timeout
	bossgolem.animation.play("start")
	nightbone.animation.play("start")
	deathgod.animation.play("start")
	loop_attack_2()


func loop_attack_2() -> void :
	await get_tree().create_timer(randf_range(4, 6)).timeout
	var laser = Laser.instantiate()
	laser.global_position = player.global_position - Vector2(randf_range(-400, 400), randf_range(800, 1000))
	laser.target_position = laser.global_position.direction_to(player.global_position)
	laser.is_oneshot = true
	get_parent().add_child(laser)
	await get_tree().create_timer(1.8).timeout
	laser.target_position = laser.global_position.direction_to(player.global_position)
	await get_tree().create_timer(0.2).timeout
	laser.set_is_casting(true)
	loop_attack_2()




func get_hurt(current_atk: float, _sourcer: Node2D, number: int) -> void :
	if !is_start:
		if can_get_hurt && !is_death:
			if !is_miss:
				can_get_hurt = false
				time_since_last_hurt = Time.get_ticks_msec()
				var direction = sign(global_position - player.global_position)
				velocity = Vector2(knock_back * number * direction.x, -100)
				animation.play("hurt")
				MusicPlayer.play_sfx("Hit")
				await get_tree().create_timer(0.1).timeout
				health.change_hp( - current_atk)
				start_blink()
		if health.is_hp_zero() && is_first_low && !is_death:
			health.can_recover_hp = false
			health.current_hp = 0
			animation.play("miss")
			is_death = true
			velocity = Vector2.ZERO
			GameEvents.boss_death.emit()
			if current_state_node != null:
				current_state_node.queue_free()

func _process(delta: float) -> void :
	super ._process(delta)
	control_hp()
	updata_bar()


func set_heading() -> void :
	if !is_attack && player != null:
		var direction: = (player.global_position - global_position).normalized()
		if direction.x > 0:
			body.scale.x = current_scale
		else:
			body.scale.x = - current_scale

func _initialize_bar() -> void :
	health_progress_bar.max_value = health.max_hp
	health_progress_bar.value = health.max_hp


func updata_bar() -> void :
	health_progress_bar.value = health.current_hp



func initialize() -> void :
	animation_player = animation

func after_start() -> void :
	switch_state(State.SPECIAL, NpcData.build().add_player(Global.player))







func change_is_attack(bo: bool = true) -> void :
	if bo:
		is_attack = !is_attack
	else:
		is_attack = bo
