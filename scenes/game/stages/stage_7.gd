extends BaseStage

const Boss: Dictionary = {
    "1": preload("res://scenes/none_player_character/Boss/night_bone.tscn"), 
    "2": preload("res://scenes/none_player_character/Boss/DeathGod.tscn"), 
    "3": preload("res://scenes/none_player_character/Boss/boss_golme.tscn"), 
    "4": preload("res://scenes/none_player_character/Boss/dream_boss.tscn"), 
}

@onready var spawn_point: Node2D = $SpawnPoint
var player: Player

func _ready() -> void :
    super ._ready()
    GameEvents.boss_death.connect(on_boss_death.bind())





func _input(event: InputEvent) -> void :
    if event.is_action_pressed("2"):
        var boss = Boss.get(str(randi_range(1, 3))).instantiate()
        boss.global_position = spawn_point.global_position
        await get_tree().create_timer(0.1).timeout
        add_child(boss)
        boss.animation.play("start")
    elif event.is_action_pressed("3"):
        var boss = Boss.get("4").instantiate()
        boss.global_position = spawn_point.global_position
        add_child(boss)
        boss.animation.play("start")

func on_boss_death() -> void :
    if player == null:
        for i in get_children():
            if i is Player:
                player = i
                break
    if player != null:
        player.health_component.max_hp += 20
        player.health_component.hp_recover_speed += 1 if player.health_component.hp_recover_speed < 10 else 0
        player.max_energy += 1 if player.max_energy < 30 else 0
        player.energy_recover_speed += 0.5 if player.energy_recover_speed < 4 else 0
