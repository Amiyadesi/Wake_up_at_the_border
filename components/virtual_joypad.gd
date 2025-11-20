extends Control

@onready var touch_screen_button_3: TouchScreenButton = $Actions / TouchScreenButton3
@onready var touch_screen_button_6: TouchScreenButton = $Actions / TouchScreenButton6
@onready var touch_screen_button_7: TouchScreenButton = $Actions / TouchScreenButton7


func _ready() -> void :
	pass



func _process(delta: float) -> void :
	if Global.current_stage == "stage_7":
		touch_screen_button_3.visible = false
		touch_screen_button_6.visible = true
		touch_screen_button_7.visible = true
	else:
		touch_screen_button_3.visible = true
		touch_screen_button_6.visible = false
		touch_screen_button_7.visible = false
