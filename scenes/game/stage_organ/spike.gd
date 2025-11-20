extends StaticBody2D

var is_action:bool = true
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_2d: Area2D = $Area2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	collision_shape_2d.shape.size = Vector2(29.5, 5.5)
	if is_action:
		loop()

func loop():
	await get_tree().create_timer(3.0).timeout
	var tween = create_tween()
	animated_sprite_2d.play("default")
	tween.tween_property(area_2d, "position", area_2d.position - Vector2(0, 12), 0.2)
	tween.parallel().tween_property(collision_shape_2d, "shape:size", collision_shape_2d.shape.size + Vector2(0, 17), 0.2)
	await get_tree().create_timer(0.8).timeout
	var tween2 = create_tween()
	tween2.tween_property(area_2d, "position", area_2d.position + Vector2(0, 12), 0.2)
	tween2.parallel().tween_property(collision_shape_2d, "shape:size", collision_shape_2d.shape.size - Vector2(0, 17), 0.2)
	loop()
	


func _on_area_2d_body_entered(body: Node2D) -> void:
	body.get_hurt(30, self, 5)
