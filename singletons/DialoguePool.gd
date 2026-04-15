extends Node

const DIALOGUE_POOL = {
	"calm": [
		"Just hanging out.",
		"Everything looks peaceful.",
		"You're doing great.",
		"I like this wallpaper.",
		"Hmm..."
	],
	"playful": [
		"Ooh, {context}? Sounds fun!",
		"Watch this!",
		"Let's click everything!",
		"Race you across the screen!",
		"I'm feeling energetic!"
	],
	"helpful": [
		"Need some help there?",
		"Are you stuck? I can try to help.",
		"Maybe try a different file?",
		"Want me to search for documentation?",
		"Take a deep breath! You got this."
	],
	"silly": [
		"skibidi bop mm dada",
		"I am the master of the desktop!",
		"*rolls around*",
		"Do you have any snacks? Digital ones?",
		"blep."
	],
	"sleep": [
		"Zzz...",
		"*soft snoring*",
		"Mumble mumble... treats...",
		"..."
	]
}

func get_dialogue_for_mood(mood: String, context: String = "") -> String:
	var pool = DIALOGUE_POOL.get(mood, DIALOGUE_POOL["calm"])
	var msg = pool[randi() % pool.size()]
	
	if context != "":
		msg = msg.replace("{context}", context)
		
	return msg
