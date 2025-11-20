extends BaseStage

const bossbgm: = preload("res://assets/Mp3/PerituneMaterial_Gothic_Dark_loop.mp3")
const bossbone: = preload("res://scenes/none_player_character/Boss/night_bone.tscn")


@onready var npc: Npc = $Npc
@onready var npc_2: Npc = $Npc2
@onready var node_2d: Node2D = $Node2D
@onready var collision_shape_2d: CollisionShape2D = $StaticBody2D2 / CollisionShape2D
@onready var tile_map_layer: TileMapLayer = $TileMapLayer / TileMapLayer

var quest_item: Area2D
var snail: Snail

var death_enemy: int = 0
	

func _ready() -> void :
	super ._ready()
	GameEvents.boss_death.connect(on_boss_death.bind())


func boss_start() -> void :
	npc_2.visible = false
	npc_2.collision_layer = 0
	tile_map_layer.queue_free()
	collision_shape_2d.visible = true
	collision_shape_2d.disabled = false
	var boss = bossbone.instantiate()
	boss.global_position = node_2d.global_position
	add_child(boss)
	boss.animation.play("start")
	await boss.animation.animation_finished
	get_tree().paused = true

func contin() -> void :
	MusicPlayer.play_bgm(bossbgm)
	get_tree().paused = false






func on_enemy_death(enemy: BaseEnemy) -> void :
	death_enemy += 1
	if death_enemy == 6:
		for child in get_children():
			if child.is_in_group("Item"):
				quest_item = child
				break
		for child in get_children():
			if child is Snail:
				snail = child
				break
		snail.global_position = node_2d.global_position
	if enemy is Snail:
		if quest_item != null:
			quest_item.global_position = enemy.global_position
			quest_item.scale = enemy.body.scale
	await enemy.animation_player.animation_finished
	enemy.queue_free()


func on_quest_complete() -> void :
	npc_2.dialogue_start = "stage2_1_1"
	npc.dialogue_start = "stage2_3"
	GlobalSave.save_game()

func on_boss_death() -> void :
	npc_2.collision_layer = 32
	next_stage.visible = true
	next_stage.monitoring = true
	collision_shape_2d.visible = false
	collision_shape_2d.disabled = true
	npc_2.dialogue_start = "stage2_2"
	npc_2.action()
