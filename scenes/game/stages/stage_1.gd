extends BaseStage


@onready var node_2d: Node2D = $Node2D
@onready var label: Label = $CanvasLayer/Label
@onready var timer: Timer = $Timer

var quest_item: Area2D
var dia_number: int


func _init() -> void :
	GameEvents.all_quest_completed.connect(on_all_quest_complete.bind())
	GameEvents.dialog_end.connect(on_dialog_end.bind())


func _ready() -> void :
	super ._ready()
	if npcs[3] != null:
		npcs[3].visible = false
	next_stage.visible = false
	for child in get_children():
			if child.is_in_group("Item"):
				quest_item = child
				break
	quest_item.visible = false



func _process(delta: float) -> void:
	if timer.time_left != 0:
		label.text = str(int(timer.time_left))





func on_dialog_end(id: String) -> void :
	if id == "2":
		for child in get_children():
			if child.is_in_group("Item"):
				quest_item = child
				break
		quest_item.visible = true
		label.show()
		Global.player.global_position = node_2d.global_position
		timer.start()
	elif id == "4":
		next_stage.visible = true


func on_all_quest_complete() -> void :
	for child in get_children():
		if child is Npc:
			npcs.append(child)
	npcs[2].action()
	timer.stop()
	npcs[3].visible = true


func _on_timer_timeout() -> void:
	GlobalSave.load_game()
