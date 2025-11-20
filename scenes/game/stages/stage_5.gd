extends BaseStage

const bgm: = preload("res://assets/Mp3/beforefight.mp3")
const Rain: = preload("res://scenes/game/stage_organ/weather_rain.tscn")

@onready var npc: Npc = $Npc
@onready var npc_2: Npc = $Npc2

var player_death_time: int
var current_boss: int = 4

func _ready() -> void :
	super ._ready()

	GameEvents.player_death.connect(on_player_death.bind())
	GameEvents.boss_death.connect(on_boss_death.bind(), CONNECT_REFERENCE_COUNTED)
	GameEvents.final_boss_first_low.connect(on_first_low.bind())
	await get_tree().create_timer(21).timeout
	if MusicPlayer.bgm_player.stream == bgm:
		var rain = Rain.instantiate()
		add_child(rain)


func on_player_death() -> void :
	player_death_time += 1
	if player_death_time == 1:
		npc.dialogue_start = "fuhuo"
		Global.player.health_component.max_hp += 50
		Global.player.max_energy += 8
		Global.player.energy_recover_speed += 1.5
		npc.action()
		Global.player.process_mode = Node.PROCESS_MODE_ALWAYS
		get_tree().paused = true
		await GameEvents.dialog_end
		Global.player.health_component.current_hp = Global.player.health_component.max_hp
		Global.player.current_energy = Global.player.max_energy
		Global.player.health_component.can_recover_hp = true
		Global.player.switch_state(Player.State.MOVE)
		get_tree().paused = false
	else:
		get_parent().to_end("end1")

func on_boss_death() -> void :
	current_boss -= 1
	if current_boss == 0:
		if Global.screct1 && Global.screct2 && Global.screct0:
			get_parent().to_end("end3")
		else:
			get_parent().to_end("end2")

func on_first_low() -> void :
	npc_2.dialogue_start = "bossmiss"
	npc_2.action()
	get_tree().paused = true
	await GameEvents.dialog_end
	get_tree().paused = false

func _on_area_2d_body_entered(body: Node2D) -> void :
	npc_2.action()
	await GameEvents.dialog_end
	for i in get_children():
		if i is BaseEnemy:
			i.animation_player.play("start")
			await i.animation_player.animation_finished
			MusicPlayer.play_bgm(preload("res://assets/Mp3/Bossfight.mp3"))
			for j in get_children():
				if j is Rain:
					j.queue_free()
			break
	$Area2D.queue_free()
