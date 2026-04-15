extends Node

func update_mood(context: Dictionary) -> String:
	var now: int = Time.get_ticks_msec()
	
	# If currently silly, check if duration expired
	if StateManager.mood == "silly":
		if now > StateManager.silly_timeout:
			return "calm"
		else:
			return "silly"
	
	# Sleep overrides everything if truly idle
	if context["idleLong"] and StateManager.consecutive_idle_ms > 15000:
		StateManager.is_sleeping = true
		return "sleep"
	else:
		StateManager.is_sleeping = false
		
	# Active triggers
	if context["userStuck"]:
		return "helpful"
	if context["newApp"] or context["activeUsage"]:
		return "playful"
		
	# Rare chaotic state
	if StateManager.mood == "calm" and randf() < 0.05:
		# Random time between 5000 and 15000 ms
		StateManager.silly_timeout = now + int(randf_range(5000, 15000))
		return "silly"
		
	return "calm"
