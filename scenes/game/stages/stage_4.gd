extends BaseStage

const bossbgm: = preload("res://assets/Mp3/Gravity Tyrant.mp3")
const bossdeath: = preload("res://scenes/none_player_character/Boss/DeathGod.tscn")

var quest_item: Area2D
var cur_enemy: int
@onready var npc_2: Npc = $Npc2
@onready var static_body_2d: StaticBody2D = $StaticBody2D
@onready var tile_map_layer: TileMapLayer = $TileMapLayer


func _ready() -> void :
	super ._ready()
	GameEvents.dialog_end.connect(on_dialog_end.bind())
	GameEvents.boss_death.connect(on_boss_death.bind())
	for i in get_children():
		if i is BaseEnemy:
			cur_enemy += 1
	if cur_enemy == 0:
		on_quest_complete()


func on_enemy_death(enemy: BaseEnemy) -> void :
	for i in get_children():
		if i is BaseEnemy:
			cur_enemy += 1
	for child in get_children():
		if child.is_in_group("Item"):
			quest_item = child
			break
	if cur_enemy == 1:
		quest_item.global_position = enemy.global_position - Vector2(0, 20)

	await enemy.animation_player.animation_finished
	enemy.queue_free()
	cur_enemy = 0


func on_quest_complete() -> void:
	npc_2.dialogue_start = "stage4_2"
	npc_2.is_once = true
	next_stage.visible = true
	next_stage.monitoring = true
	static_body_2d.visible = true
	GlobalSave.save_game()

func on_dialog_end(id: String) -> void :
	if id == "2":
		if npc_2 != null:
			npc_2.queue_free()
			next_stage.visible = true
			next_stage.monitoring = true
			static_body_2d.visible = true
		var tween = create_tween()
		tween.tween_property(tile_map_layer, "modulate", Color(0, 0, 0, 1), 4.0)
		tween.tween_callback(on_tween_end)

func on_tween_end() -> void :
	var boss = bossdeath.instantiate()
	next_stage.visible = false
	next_stage.monitoring = false
	static_body_2d.visible = false
	boss.global_position = Global.player.global_position + Vector2(150, 0)
	add_child(boss)
	boss.animation.play("start")
	MusicPlayer.play_bgm(bossbgm)

func on_boss_death() -> void:
	next_stage.visible = true
	next_stage.monitoring = true
	static_body_2d.visible = true
