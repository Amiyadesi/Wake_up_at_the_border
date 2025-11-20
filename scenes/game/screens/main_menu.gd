
class_name Main_Menu
extends Screen

@onready var start: Button = %Start
@onready var load_game: Button = %Load
@onready var option: Button = %Set
@onready var exit: Button = %Exit
@onready var v: VBoxContainer = $Control / V
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var v_2: VBoxContainer = $Control / V2
@onready var story: Button = $Control / V2 / story
@onready var fight: Button = $Control / V2 / fight

func _ready() -> void :
	Global.current_screen = self
	start.pressed.connect(on_start_pressed.bind())
	load_game.pressed.connect(on_load_pressed.bind())
	option.pressed.connect(on_option_pressed.bind())
	exit.pressed.connect(on_exit_pressed.bind())
	story.pressed.connect(on_story_pressed.bind())
	fight.pressed.connect(on_fight_pressed.bind())
	MusicPlayer.setup_ui_sounds(self)

	if ResourceLoader.exists("user://savegame.tres"):
		load_game.disabled = false

func on_start_pressed() -> void :
	var file_path = "user://savegame.tres"
	var dir = DirAccess.open("user://")
	if dir.file_exists(file_path):
		dir.remove(file_path)
		print("已删除")
	v.visible = false
	v_2.visible = true

func on_load_pressed() -> void :
	GameEvents.is_load_game = true
	GlobalSave.load_game()
	v.visible = false


func on_option_pressed() -> void :
	transition_state(TheGame.ScreenType.SETTING)
	v.visible = false


func on_exit_pressed() -> void :
	get_tree().quit()
	v.visible = false




func on_story_pressed() -> void :
	Global.current_stage = "stage_0"
	transition_state(TheGame.ScreenType.IN_GAME)

func on_fight_pressed() -> void :
	Global.current_stage = "stage_7"
	transition_state(TheGame.ScreenType.IN_GAME)


func _on_animation_player_animation_finished(_anim_name: StringName) -> void :
	await get_tree().create_timer(0.5).timeout
	MusicPlayer.play_bgm(preload("res://assets/Mp3/21_loop.mp3"))
	animation_player.play("loop")
