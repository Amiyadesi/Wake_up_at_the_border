
class_name Player
extends CharacterBody2D

const Canying: = preload("res://scenes/player/canying.tscn")


const DURATION_BETWEEN_HURT: = 3000


enum State{
	ATTACK, 
	MOVE, 
	AIR, 
	DEFEND, 
	HURT, 
	AIR_KICK, 
	AIR_LAND_ATK, 
	AIR_ATK, 
	KICK, 
	LASER, 
	DASH, 
}


@export_group("Attribute")
@export var max_energy: float
@export var energy_recover_speed: float
@export var knock_back: float
@export_group("Skill")
@export var can_defend: bool
@export var can_double_jump: bool
@export var can_fly_kick: bool
@export var can_air_atk: bool
@export var can_laser: bool
@export var can_dash: bool
@export_group("Move")
@export var acceleration: float
@export var friction: float
@export var walk_speed: float
@export var run_speed: float
@export var jump_speed: float


var heading: int = 1

var state_factory: = PlayerStateFactory.new()

var current_state: PlayerState

var current_energy: float

var can_be_hurt: bool = true

var can_recover_energy: bool = true

var is_defend: bool = false
var is_absorb: bool = false
var can_move: bool = true
var has_summon: bool = false

var is_laser: bool = false
var apply_gravity: bool = true




var time_since_last_hurt: = Time.get_ticks_msec()


@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var body: Node2D = %Body
@onready var interact_area: Area2D = %InteractArea
@onready var health_component: Health = %Health
@onready var attack_component: Attack = %Attack
@onready var quest_conponent: Node2D = $QuestConponent
@onready var quest_manager: Node2D = $QuestManager
@onready var energy_progress_bar: TextureProgressBar = %EnergyProgressBar
@onready var health_progress_bar: TextureProgressBar = %HealthProgressBar
@onready var laser: RayCast2D = %Laser
@onready var animated_sprite_2d: AnimatedSprite2D = $Body / AnimatedSprite2D
@onready var timer_2: Timer = $Timer2
@onready var summon: AnimatedSprite2D = $Body / Summon


var camera_2d: Camera2D


var current_timer: Timer = null


func _ready() -> void :
	camera_2d = Global.camera
	Global.player = self
	GameEvents.dialog_end.connect(exit_dialog.bind())
	_initialize_skill()
	switch_state(State.MOVE)


func _process(delta: float) -> void :
	set_heading()
	recover_energy(delta)
	set_firction(delta)
	updata_bar()
	control_shader()
	move_and_slide()


func switch_state(state: State, data: PlayerData = PlayerData.new()) -> void :
	if current_state:
		current_state.queue_free()
	current_state = state_factory.change_state(state)
	current_state.setup(self, animation_player, interact_area, quest_conponent, quest_manager, health_component, attack_component, data)
	current_state.state_change.connect(switch_state.bind())
	current_state.name = "PlayerState" + str(state)
	call_deferred("add_child", current_state)


func get_hurt(current_atk: float, sourcer: Node2D, lose_energy: float = 1) -> void :
	if is_laser:
		current_energy -= 2
	elif is_absorb:
		can_be_hurt = false
		MusicPlayer.play_sfx("Absorb")
		FreezeManager.frame_freeze(0.2, 10)
		animation_player.play("absorb")
		health_component.current_hp += min(current_atk / 2, 20)
		current_energy += 3
		is_absorb = false
		var direction = sign(global_position - sourcer.global_position)
		velocity = Vector2(knock_back * direction.x * -2, -100)
		if sourcer.is_in_group("Enemy"):
			sourcer.knock_back *= 2
			sourcer.get_hurt(min(current_atk / 2, 20), self, 1)
			sourcer.knock_back /= 2
		await animation_player.animation_finished
		switch_state(State.MOVE)
	elif is_defend && current_energy >= lose_energy:
		MusicPlayer.play_sfx("Defend")
		current_energy -= lose_energy
		if sourcer.is_in_group("Enemy"):
			sourcer.knock_back *= 2
			sourcer.get_hurt(min(current_atk / 2, 20), self, 1)
			sourcer.knock_back /= 2
	elif can_be_hurt:
		can_be_hurt = false
		current_energy += 0.5
		health_component.change_hp( - current_atk)
		start_blink()
		switch_state(State.HURT, PlayerData.build().add_body(sourcer))




func start_blink():
	var blink_timer = Timer.new()
	current_timer = blink_timer
	blink_timer.wait_time = 3.0
	blink_timer.one_shot = true
	time_since_last_hurt = Time.get_ticks_msec()
	blink_timer.connect("timeout", Callable(self, "_on_blink_timeout"))
	blink_timer.autostart = true
	call_deferred("add_child", blink_timer)
	$Body.modulate = Color(1, 1, 1, 0.5)


func _on_blink_timeout():
	$Body.modulate.a = 1.0 if $Body.modulate.a < 1.0 else 0.5
	if Time.get_ticks_msec() - time_since_last_hurt > DURATION_BETWEEN_HURT:
		can_be_hurt = true
		$Body.modulate = Color(1, 1, 1, 1)
		if current_timer != null:
			current_timer.queue_free()


func set_heading() -> void :
	if !is_defend && !is_laser:
		if velocity.x > 0:
			body.scale.x = abs(body.scale.x)
			heading = 1
		elif velocity.x < 0:
			body.scale.x = - abs(body.scale.x)
			heading = -1


func recover_energy(delta: float) -> void :
	if can_recover_energy:
		current_energy = min(current_energy + energy_recover_speed * delta, max_energy)


func set_firction(delta: float) -> void :
	if !is_on_floor() && apply_gravity:
		velocity += get_gravity() * delta




func updata_bar() -> void :
	health_progress_bar.max_value = health_component.max_hp
	health_progress_bar.value = health_component.current_hp
	energy_progress_bar.max_value = max_energy
	energy_progress_bar.value = current_energy

func reload_skill() -> void :
	can_defend = Global.player_skill[0]
	can_double_jump = Global.player_skill[1]
	can_air_atk = Global.player_skill[2]
	can_fly_kick = Global.player_skill[3]
	health_component.can_recover_hp = Global.player_skill[4]
	can_laser = Global.player_skill[5]
	can_dash = Global.player_skill[6]

func on_save_game(save_data: Array[SavedData]):
	var my_data: PlayerResource = PlayerResource.new()
	my_data.is_have_screct0 = Global.screct0
	my_data.is_have_screct1 = Global.screct1
	my_data.is_have_screct2 = Global.screct2
	my_data.position = global_position
	my_data.current_atk = attack_component.atk
	my_data.current_energy = current_energy
	my_data.energy_recover_speed = energy_recover_speed
	my_data.max_energy = max_energy
	my_data.max_hp = health_component.max_hp
	my_data.player_skill = Global.player_skill
	my_data.current_hp = health_component.current_hp
	my_data.scene_path = scene_file_path
	my_data.quests = quest_manager.quests
	my_data.jump_speed = jump_speed

	save_data.append(my_data)

func on_before_load_game():
	get_parent().remove_child(self)
	queue_free()

func on_load_game(save_data: SavedData):
	var saved_data: PlayerResource = save_data
	Global.screct0 = saved_data.is_have_screct0
	Global.screct1 = saved_data.is_have_screct1
	Global.screct2 = saved_data.is_have_screct2
	global_position = saved_data.position
	attack_component.atk = saved_data.current_atk
	current_energy = saved_data.current_energy
	energy_recover_speed = saved_data.energy_recover_speed
	max_energy = saved_data.max_energy
	health_component.max_hp = saved_data.max_hp
	Global.player_skill = saved_data.player_skill
	health_component.current_hp = saved_data.current_hp
	jump_speed = saved_data.jump_speed
	for quest in saved_data.quests.values():
		quest_manager.add_quest(quest)

	reload_skill()

func _initialize_skill() -> void :
	Global.player_skill[0] = can_defend
	Global.player_skill[1] = can_double_jump
	Global.player_skill[2] = can_air_atk
	Global.player_skill[3] = can_fly_kick
	Global.player_skill[4] = health_component.can_recover_hp
	Global.player_skill[5] = can_laser
	Global.player_skill[6] = can_dash

func control_shader() -> void :
	if is_defend || is_laser || !can_be_hurt:
		animated_sprite_2d.set_instance_shader_parameter("outline_width", 0.5)
	else:
		animated_sprite_2d.set_instance_shader_parameter("outline_width", 0)

func create_canying() -> void :
	if abs(velocity.x) > run_speed * 2 && can_dash:
		var c = Canying.instantiate()
		c.scale = Vector2(2.3, 2.3) if body.scale.x > 0 else Vector2(-2.3, 2.3)
		c.global_position = global_position - Vector2(0, 41.4)
		var properties: = [
			"sprite_frames", 
			"animation", 
			"frame", 
		]

		for i in properties:
			c.set(i, animated_sprite_2d.get(i))

		get_parent().add_child(c)

func exit_dialog(_id: String) -> void :
	can_move = true


func _on_timer_2_timeout() -> void :
	if is_absorb:
		is_absorb = false
