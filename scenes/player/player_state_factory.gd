
class_name PlayerStateFactory

var states: Dictionary = {}

func _init() -> void :

    states = {
        Player.State.ATTACK: PlayerStateAttack, 
        Player.State.MOVE: PlayerStateMove, 
        Player.State.AIR: PlayerStateAir, 
        Player.State.DEFEND: PlayerStateDefend, 
        Player.State.HURT: PlayerStateHurt, 
        Player.State.AIR_KICK: PlayerStateAirKick, 
        Player.State.AIR_LAND_ATK: PlayerStateAirLandAtk, 
        Player.State.AIR_ATK: PlayerStateAirAtk, 
        Player.State.KICK: PlayerStateKick, 
        Player.State.DASH: PlayerStateDash, 
        Player.State.LASER: PlayerStateLaser
    }


func change_state(state: Player.State) -> PlayerState:
    assert (states.has(state))
    return states.get(state).new()
