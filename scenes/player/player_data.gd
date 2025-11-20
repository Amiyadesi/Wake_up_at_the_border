class_name PlayerData


var target: Node2D
var is_double_jump: bool = false

static func build() -> PlayerData:
    return PlayerData.new()

func add_body(Body: Node2D) -> PlayerData:
    target = Body
    return self

func change_double_jump() -> PlayerData:
    is_double_jump = true
    return self
