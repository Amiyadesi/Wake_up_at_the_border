class_name Summon
extends AnimatedSprite2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@export var speed: float

func _ready() -> void :
	animation_player.play("start")

func _physics_process(delta: float) -> void :
	var direction = global_position.direction_to(Global.player.global_position - Vector2(0, 50))
	global_position += speed * direction * delta


func _on_area_2d_body_entered(body: Player) -> void :
	if body.is_defend || body.is_laser:
		body.current_energy -= 2.5
	elif !body.can_be_hurt:
		body.current_energy -= 1
		return
	else:
		body.summon.play("has_summon")
		body.has_summon = true
	animation_player.play("death")


func _on_timer_timeout() -> void:
	queue_free()
