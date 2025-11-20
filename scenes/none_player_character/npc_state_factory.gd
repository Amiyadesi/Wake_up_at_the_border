




class_name NpcStateFactory




var states: Dictionary = {}




func _init() -> void :
    states = {
        BaseEnemy.State.ATTACK: NpcStateAttack, 
        BaseEnemy.State.MOVE: NpcStateMove, 
        BaseEnemy.State.AIR: NpcStateAir, 
        BaseEnemy.State.HURT: NpcStateHurt, 
        BaseEnemy.State.SPECIAL: NpcStateSpecial, 
        BaseEnemy.State.AIR_MOVE: NpcStateAirMove, 
    }



func change_state(state: BaseEnemy.State) -> NpcState:

    assert (states.has(state))

    return states.get(state).new()
