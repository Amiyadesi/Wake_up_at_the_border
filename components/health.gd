
extends Node2D
class_name Health


@export_category("Health Settings")
@export var max_hp: float = 100.0
@export var hp_recover_speed: float = 0.0
@export var can_recover_hp: bool = false
@export var can_show: bool = true



@onready var parent: Node2D = $".."
@onready var texture_progress_bar: TextureProgressBar = $TextureProgressBar





var current_hp: float





func _ready() -> void :
	texture_progress_bar.visible = can_show
	texture_progress_bar.max_value = max_hp
	texture_progress_bar.value = max_hp
	current_hp = max_hp



func change_hp(amount: float) -> void :
	var old_hp = current_hp
	current_hp = min(current_hp + amount, max_hp)







func is_hp_zero() -> bool:
	return current_hp <= 0

func get_current_hp() -> float:
	return current_hp

func get_hp_percentage() -> float:
	return current_hp / max_hp * 100.0


func _process(delta: float) -> void :
	texture_progress_bar.value = current_hp
	if can_recover_hp and current_hp < max_hp:
		change_hp(hp_recover_speed * delta)
