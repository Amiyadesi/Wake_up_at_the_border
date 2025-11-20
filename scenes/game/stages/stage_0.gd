extends BaseStage

@onready var npc: Npc = $Npc
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var animated_sprite_2d_2: AnimatedSprite2D = $AnimatedSprite2D2

func _on_area_2d_body_entered(body: Node2D) -> void:
	npc.dialogue_start = "stage0"
	npc.action()
	$Area2D.queue_free()

func show(body: Node2D) -> void:
	body.can_move = false
	animated_sprite_2d.play("start")
	await animated_sprite_2d.animation_finished
	npc.dialogue_start = "stage0_1"
	npc.action()
	animated_sprite_2d.play("idle")
	await GameEvents.dialog_end
	get_parent().next_stage()
			

func hurt() -> void:
	animated_sprite_2d_2.global_position = Global.player.global_position - Vector2(30,50)
	animated_sprite_2d_2.play("start")
	for i in get_children():
		if i is Player:
			i.get_hurt(2000, self, 20)
			break
	
