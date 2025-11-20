

extends Node2D
class_name Attack

@export var atk: float = 10.0

@export var max_atk_index: int = 3
@export var only_once: bool
@export var check_between: float
@export var increase_knock: float = 1.0



@onready var attack_area: Area2D = $AttackArea
@onready var sourcer: Node2D = $"../.."
@onready var collision_shape_2d: CollisionShape2D = $AttackArea / CollisionShape2D

var time_since_check: = Time.get_ticks_msec()

var is_useful_attack: bool = false

func _ready() -> void :
	set_process(false)
	process_check()



func get_attack_number() -> float:
	print(atk)
	return atk


func check_attack(number: int = 1):
	for body in attack_area.get_overlapping_bodies():
		if body.has_method("get_hurt"):
			body.knock_back *= increase_knock
			body.get_hurt(get_attack_number(), sourcer, number)
			body.knock_back /= increase_knock
			is_useful_attack = true
	if only_once:
		queue_free()
	if attack_area.get_overlapping_bodies().is_empty():
		is_useful_attack = false

func _process(_delta: float) -> void :
	process_check()

func process_check() -> void :
	if check_between != 0:
		set_process(true)
		if Time.get_ticks_msec() - time_since_check > check_between:
			time_since_check = Time.get_ticks_msec()
			check_attack()
