class_name ScreenData

var latest_screen: String
var current_end: String

static func buide() -> ScreenData:
    return ScreenData.new()

func last_screen(current_screen: String) -> ScreenData:
    latest_screen = current_screen
    return self

func get_end(end: String) -> ScreenData:
    current_end = end
    return self
