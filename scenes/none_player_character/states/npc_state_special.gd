
class_name NpcStateSpecial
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
	if !is_attack:
		attack_timer -= delta

	var distance = npc.global_position.distance_squared_to(target.global_position)

	if distance > (npc.attack_range * npc.attack_range) && !is_attack:
		_chase_target(delta)
	else:
		_perform_attack()


func _chase_target(_delta: float) -> void :
	var direction = (target.global_position - npc.global_position).normalized()
	npc.velocity.x = direction.x * npc.run_speed

	if abs(npc.velocity.x) > 0:
		animation.play("move")
		if randf_range(0, 1) > 0.99:
			npc.velocity.x = 0
			if attack_conpoment.max_atk_index > 2:
				animation.play("attack_" + rand_index())
			else:
				animation.play("attack_2")
			set_process(false)
			await animation.animation_finished
			set_process(true)



func _perform_attack() -> void :
	npc.velocity.x = 0
	if attack_timer <= 0 and can_attack:
		is_attack = true
		if attack_conpoment.max_atk_index > 2:
			animation.play("attack_" + rand_index())
		else:
			animation.play("attack_" + rand_index_2())
		attack_timer = npc.attack_colddown
		can_attack = false



		await animation.animation_finished


		attack_combo = (attack_combo % 3) + 1
		is_attack = false
		can_attack = true

func rand_index() -> String:
	var number = randi_range(0, 9)
	if number < 5:
		return "1"
	elif number < 8:
		return "3"
	else:
		return "2"

func rand_index_2() -> String:
	var number = randi_range(0, 9)
	if number < 7:
		return "1"
	else:
		return "2"
