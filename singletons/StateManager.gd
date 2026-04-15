extends Node

var mood: String = "calm"           # calm, playful, helpful, silly, chatting, thinking, sleep
var action: String = "idle"         # idle, walk, look, react, spin
var is_sleeping: bool = false
var silly_timeout: int = 0          # Time in milliseconds
var last_spoke: int = 0             # Time in milliseconds
var last_interaction: int = 0       # Time in milliseconds
var consecutive_idle_ms: int = 0
var current_app: String = "Desktop"

# Specific cooldowns
var cooldowns: Dictionary = {
	"appSwitch": 0,
	"stuckPrompt": 0
}

func _ready():
	last_interaction = Time.get_ticks_msec()
