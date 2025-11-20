
extends Screen
class_name WorldScreen

const SPARK: = preload("res://components/spark.tscn")


const STAGE_PATH: = "res://scenes/game/stages/"
const STAGE_PREFIX: = "stage_"


var _stage_array: = []

var _stage_cache: = {}

var current_stage: Node = null

var _is_transitioning: = false



func _ready() -> void :

	Global.current_screen = self
	_preload_stages()
	if Global.current_stage != "":
		change_stage(Global.current_stage)
	else:
		change_stage("stage_0")
	GameEvents.spawn_spark.connect(on_spark_spawn.bind())
	GameEvents.stage_end.connect(next_stage.bind())


func _preload_stages() -> void :
	var dir = DirAccess.open(STAGE_PATH)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tscn"):
				var stage_name = file_name.get_basename()
				var stage_path = STAGE_PATH + file_name
				_stage_array.append(stage_path)
				_stage_cache[stage_name] = load(_stage_array[-1])
			file_name = dir.get_next()
		dir.list_dir_end()



func change_stage(stage_name: String) -> void :
	if _is_transitioning:
		return

	_is_transitioning = true
	GameEvents.stage_changing.emit(stage_name)
	MusicPlayer.play_sfx("ChangeScene")

	if current_stage:
		current_stage.queue_free()


	var stage_scene = _stage_cache.get(stage_name)
	if not stage_scene:
		push_error("Stage not found: " + stage_name)
		_is_transitioning = false
		return



	current_stage = stage_scene.instantiate()
	Global.current_scene = current_stage
	add_child(current_stage)


	Global.current_stage = stage_name


	GameEvents.stage_changed.emit()
	_is_transitioning = false


func next_stage() -> void :
	Global.loader_screen.rand_shader_fade()
	await Global.loader_screen.animation_player.animation_finished
	if not Global.current_stage:
		change_stage(STAGE_PREFIX + "1")
		return

	var current_number = int(Global.current_stage.trim_prefix(STAGE_PREFIX))
	var _next_stage = STAGE_PREFIX + str(current_number + 1)

	if _stage_cache.has(_next_stage):
		change_stage(_next_stage)

		Global.loader_screen.is_lode_down = true
	else:
		printerr("Stage not Found", _next_stage)


func reload_current_stage() -> void :
	if Global.current_stage:
		change_stage(Global.current_stage)

func on_spark_spawn(position: Vector2) -> void :
	var spark = SPARK.instantiate()
	spark.global_position = position
	add_child(spark)

func to_end(end: String) -> void :
	if end == "end1":
		transition_state(TheGame.ScreenType.THE_END, ScreenData.buide().get_end(end))
	elif end == "end2":
		transition_state(TheGame.ScreenType.THE_END, ScreenData.buide().get_end(end))
	elif end == "end3":
		transition_state(TheGame.ScreenType.THE_END, ScreenData.buide().get_end(end))
	else:
		printerr("End not found")




func get_current_stage() -> Node:
	return current_stage

func _input(event: InputEvent) -> void :
	if event.is_action_pressed("set") && Global.player.can_move:
		GameEvents.set_end.emit()
		$CanvasLayer / SettingComponent.visible = !$CanvasLayer / SettingComponent.visible
		get_tree().paused = true
		Global.player.can_move = false
		MusicPlayer.stop_sfx("Move")
	elif event.is_action_pressed("1"):
		next_stage()
