



extends Node


signal player_death


signal dialog_end(npc_id: String)
signal get_quest
signal quest_complete
signal all_quest_completed
signal push_quest(npc_id: String, quest_id: String)



signal spawn_spark(position: Vector2)
signal stage_changed
signal stage_changing(stage_name: String)
signal stage_ready(stage_name: String)
signal stage_end


signal set_change
signal set_end

signal boss_death
signal boss_start
signal final_boss_first_low

signal enemy_death(enemy: BaseEnemy)

signal end2
signal end3

var is_load_game: = false

func dialogue_end(npc_id: String = "") -> void :
	dialog_end.emit(npc_id)
