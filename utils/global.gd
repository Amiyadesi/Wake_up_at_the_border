
extends Node



var player: Player = null
var player_skill: Array = [false, false, false, false, false, false, false]
var camera: Camera2D


var current_stage: String = ""
var current_scene: Node
var current_screen: Screen

var loader_screen: LoaderScreen

var load_time: Array = [0, 0, 0, 0, 0, 0, 0, 0]

var is_first_talk_1: bool = false
var is_first_talk_2: bool = false
var is_first_talk_3: bool = false
var is_first_talk_4: bool = false

var screct0: bool = false
var screct1: bool = false
var screct2: bool = false

var is_end: bool = false



var current_setting: Dictionary = {
	"Master": 0.5, 
	"BGM": 0.5, 
	"SFX": 0.5, 
	"Strength": 0.5, 
}
