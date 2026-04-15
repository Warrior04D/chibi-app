extends Node

var history: Array = []

func add_memory(memory: Dictionary):
	history.append(memory)
	if history.size() > 50:
		history.pop_front()
		
func get_history() -> Array:
	return history

func send_message(user_message: String) -> String:
	add_memory({"role": "user", "content": user_message})
	
	# Simulate network delay
	await get_tree().create_timer(1.0 + randf()).timeout
	
	var response_text: String = ""
	var lower_msg = user_message.to_lower()
	
	if "hello" in lower_msg or "hi" in lower_msg:
		response_text = "Hello there! I'm watching your screen. jk not yet."
	elif "help" in lower_msg or "error" in lower_msg:
		response_text = "Hmm... looks like an issue. Want me to take a look? (I can't read screens yet!)"
	elif "code" in lower_msg or "bug" in lower_msg:
		response_text = "Coding time! Don't forget to take breaks."
	else:
		var generic_answers = [
			"That's interesting!",
			"Tell me more about it.",
			"I'm just a little chibi, I don't know much yet.",
			"Are you procrastinating? 😏",
			"I agree completely! (What did you say?)"
		]
		response_text = generic_answers[randi() % generic_answers.size()]
		
	add_memory({"role": "assistant", "content": response_text})
	return response_text
