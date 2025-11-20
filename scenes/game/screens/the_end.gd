class_name TheEnd
extends Screen

const Dir: Dictionary = {
	"end1": preload("res://assets/Mp3/133_loop.mp3"), 
	"end2": preload("res://assets/Mp3/Dreamer\'s Domain.mp3"), 
	"end3": preload("res://assets/Mp3/Soaring In Ambition.mp3"), 
}

@onready var npc: Npc = $Npc
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var animated_sprite_2d_2: AnimatedSprite2D = $AnimatedSprite2D2

func _ready() -> void :
	npc.dialogue_start = screen_data.current_end
	npc.action()
	GameEvents.dialog_end.connect(on_dialogue_end.bind())
	GameEvents.end2.connect(on_end2.bind())
	GameEvents.end3.connect(on_end3.bind())





func on_dialogue_end(_i: String) -> void :
	transition_state(TheGame.ScreenType.MAIN_MENU)


func on_end2() -> void :
	animated_sprite_2d_2.play("end2")
	MusicPlayer.play_bgm(Dir.get(screen_data.current_end))

func on_end3() -> void :
	animated_sprite_2d_2.play("end3")
	MusicPlayer.play_bgm(Dir.get(screen_data.current_end))

func on_time_out() -> void :
	animation_player.play(screen_data.current_end)
	animated_sprite_2d.play(screen_data.current_end)
	if screen_data.current_end == "end1":
		animated_sprite_2d_2.play(screen_data.current_end)
	MusicPlayer.play_bgm(Dir.get(screen_data.current_end))
