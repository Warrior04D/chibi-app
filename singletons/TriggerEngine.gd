extends Node

# Mocking the screen awareness
var mock_tick: int = 0

func get_context() -> Dictionary:
	mock_tick += 1
	StateManager.consecutive_idle_ms += 2000 # Assuming ~2s tick rate

	# Simulate user suddenly moving mouse
	var simulated_active: bool = randf() > 0.7
	if simulated_active:
		StateManager.consecutive_idle_ms = 0

	var idle_long: bool = StateManager.consecutive_idle_ms > 10000 # 10s idle
	
	var new_app: bool = false
	var switched_app_name: String = ""
	if mock_tick % 10 == 0:
		new_app = true
		switched_app_name = "YouTube" if randf() > 0.5 else "VS Code"
		StateManager.consecutive_idle_ms = 0
		StateManager.current_app = switched_app_name

	var user_stuck: bool = StateManager.consecutive_idle_ms > 6000 and not new_app
	
	return {
		"idleLong": idle_long,
		"userStuck": user_stuck,
		"activeUsage": simulated_active,
		"newApp": new_app,
		"switchedAppName": switched_app_name
	}
