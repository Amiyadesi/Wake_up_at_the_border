class_name FireBox
extends StaticBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var fire_sprite_2d: AnimatedSprite2D = $Area2D/AnimatedSprite2D
@onready var area_2d: Area2D = $Area2D

@onready var timer: Timer = $Timer

var is_action :bool = true
var bodys:Array

func _ready() -> void:
	if is_action:
		loop()
		loop_hurt()

func loop() -> void:
	animated_sprite_2d.play("default")
	timer.start()
	await timer.timeout
	animated_sprite_2d.play("pre")
	await animated_sprite_2d.animation_finished
	animated_sprite_2d.play("fire")
	fire_sprite_2d.play("default")
	area_2d.monitoring = true
	await animated_sprite_2d.animation_finished
	area_2d.monitoring = false
	fire_sprite_2d.play("none")
	await get_tree().create_timer(0.1).timeout
	loop()

func loop_hurt():
	for i in bodys:
		if i.has_method("get_hurt"):
			i.get_hurt(20, self, 1)
	await get_tree().create_timer(0.5).timeout
	loop_hurt()


func _on_area_2d_body_entered(body: Node2D) -> void:
	bodys.append(body)


func _on_area_2d_body_exited(body: Node2D) -> void:
	bodys.erase(body)
