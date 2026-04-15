extends Node2D

const GENERAL_COOLDOWN = 15000 # ms
const APP_SWITCH_COOLDOWN = 20000 
const STUCK_COOLDOWN = 45000

var chibi_x: float = 100.0
var direction: int = 1
var screen_width: float = 500.0

@onready var animation_player = $AnimationPlayer
@onready var sprite = $Sprite2D
@onready var speech_bubble = $SpeechBubble
@onready var speech_label = $SpeechBubble/MarginContainer/Label
@onready var update_timer = $UpdateTimer

func _ready():
	screen_width = get_viewport_rect().size.x
	speech_bubble.hide()
	update_timer.timeout.connect(_on_tick)
	update_timer.start(2.0) # Tick every 2 seconds roughly equivalent to setInterval 2000

func _on_tick():
	var now = Time.get_ticks_msec()
	var context = TriggerEngine.get_context()
	
	if StateManager.mood != "chatting" and StateManager.mood != "thinking":
		StateManager.mood = MoodEngine.update_mood(context)
		
	# Placeholder for action mapper
	if StateManager.mood == "sleep":
		StateManager.action = "sleep"
	else:
		StateManager.action = "idle" # TODO integrate full action logic!
		
	if StateManager.mood != "chatting" and StateManager.mood != "thinking" and StateManager.mood != "sleep":
		
		if context["newApp"] and now > StateManager.cooldowns["appSwitch"]:
			speak(DialoguePool.get_dialogue_for_mood("playful", context["switchedAppName"]))
			StateManager.cooldowns["appSwitch"] = now + APP_SWITCH_COOLDOWN
			StateManager.last_spoke = now
			
		elif context["userStuck"] and now > StateManager.cooldowns["stuckPrompt"]:
			speak(DialoguePool.get_dialogue_for_mood("helpful"))
			StateManager.cooldowns["stuckPrompt"] = now + STUCK_COOLDOWN
			StateManager.last_spoke = now
			
		elif StateManager.mood == "silly" and now > (StateManager.last_spoke + 5000):
			speak(DialoguePool.get_dialogue_for_mood("silly"))
			StateManager.last_spoke = now
			
		elif StateManager.mood == "calm" and now > (StateManager.last_spoke + GENERAL_COOLDOWN):
			if randf() < 0.05:
				speak(DialoguePool.get_dialogue_for_mood("calm"))
				StateManager.last_spoke = now

	play_animation(StateManager.action)

func _process(delta):
	# Movement Logic
	var can_move = StateManager.mood != "chatting" and StateManager.mood != "thinking" and StateManager.mood != "sleep"
	
	if can_move:
		var should_walk = StateManager.mood == "playful" or (StateManager.action == "walk" and randf() > 0.5)
		
		if should_walk:
			chibi_x += direction * 50 * delta # 50 pixels per second
			if chibi_x > screen_width - 200 or chibi_x < 0:
				direction *= -1
			position.x = chibi_x

func play_animation(action: String):
	if animation_player and animation_player.has_animation(action):
		animation_player.play(action)

func speak(text: String):
	speech_label.text = text
	speech_bubble.show()
	
	# Animate popup
	var tween = create_tween()
	speech_bubble.modulate.a = 0
	tween.tween_property(speech_bubble, "modulate:a", 1.0, 0.3)
	
	# Hide after 4 seconds
	await get_tree().create_timer(4.0).timeout
	var hide_tween = create_tween()
	hide_tween.tween_property(speech_bubble, "modulate:a", 0.0, 0.3)
	await hide_tween.finished
	speech_bubble.hide()
