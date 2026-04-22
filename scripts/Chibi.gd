extends Node2D
# The Chibi: animated sprite + behaviour loop + interaction handling.
# Moods come from MoodEngine; concrete actions come from ActionMapper.
# Clicks/drags are emitted via EventBus so ChatUI (and anything else)
# can react without a hard reference.

const GENERAL_COOLDOWN      := 15000   # ms between ambient lines
const APP_SWITCH_COOLDOWN   := 20000
const STUCK_COOLDOWN        := 45000
const DOUBLE_CLICK_WINDOW_MS := 350
const WALK_SPEED            := 55.0    # px/sec
const EDGE_PADDING          := 60.0    # keep chibi away from window edges

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var click_area: Area2D       = $ClickArea
@onready var update_timer: Timer      = $UpdateTimer
@onready var speech_bubble: PanelContainer = $SpeechBubble
@onready var speech_label: RichTextLabel   = $SpeechBubble/MarginContainer/Label

var direction: int = 1                  # +1 walking right, -1 walking left
var screen_width: float = 500.0
var screen_height: float = 600.0

# Interaction state
var _is_dragging: bool = false
var _drag_offset: Vector2 = Vector2.ZERO
var _last_click_ms: int = 0
var _hide_tween: Tween

func _ready() -> void:
	var vp := get_viewport_rect().size
	screen_width = vp.x
	screen_height = vp.y

	# Start roughly centered at floor level
	position = Vector2(screen_width * 0.5, screen_height - 150.0)

	speech_bubble.hide()

	sprite.play("idle")

	update_timer.timeout.connect(_on_tick)
	if not update_timer.is_stopped():
		update_timer.stop()
	update_timer.start(2.0)

	# Wire input
	click_area.input_event.connect(_on_click_area_input)
	click_area.mouse_entered.connect(func(): EventBus.chibi_hovered.emit())

# ------------------------------------------------------------------
# Behaviour loop
# ------------------------------------------------------------------
func _on_tick() -> void:
	var now := Time.get_ticks_msec()
	var context: Dictionary = TriggerEngine.get_context()

	# Moods that are externally driven (chatting/thinking) should stick.
	if StateManager.mood != "chatting" and StateManager.mood != "thinking":
		StateManager.mood = MoodEngine.update_mood(context)

	# Dragging always takes priority visually
	if _is_dragging:
		StateManager.action = "idle"
	else:
		StateManager.action = ActionMapper.pick_action(StateManager.mood)

	# Speak logic (skips while chatting/thinking/sleep)
	if StateManager.mood not in ["chatting", "thinking", "sleep"]:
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

	_play_action(StateManager.action)

func _play_action(action: String) -> void:
	# Map custom/not-yet-authored actions onto available animations.
	var anim := action
	if not sprite.sprite_frames.has_animation(anim):
		anim = "idle"
	if sprite.animation != anim:
		sprite.play(anim)

# ------------------------------------------------------------------
# Movement
# ------------------------------------------------------------------
func _process(delta: float) -> void:
	if _is_dragging:
		# While dragged, follow the mouse
		position = get_global_mouse_position() - _drag_offset
		return

	if StateManager.mood in ["chatting", "thinking", "sleep"]:
		return

	if ActionMapper.is_moving_action(StateManager.action):
		position.x += direction * WALK_SPEED * delta
		if position.x > screen_width - EDGE_PADDING:
			direction = -1
		elif position.x < EDGE_PADDING:
			direction = 1
		# Flip sprite to face movement direction
		sprite.flip_h = direction < 0

# ------------------------------------------------------------------
# Interaction (click / double-click / drag)
# ------------------------------------------------------------------
func _on_click_area_input(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_on_mouse_down(event)
		else:
			_on_mouse_up(event)

func _on_mouse_down(event: InputEventMouseButton) -> void:
	var now := Time.get_ticks_msec()
	var is_double := (now - _last_click_ms) <= DOUBLE_CLICK_WINDOW_MS
	_last_click_ms = now

	if is_double:
		# Double-click -> open chat
		EventBus.chibi_double_clicked.emit()
		EventBus.open_chat_requested.emit()
		speak("Hey! 😄")
		return

	# Single click: start potential drag + tiny reaction
	_is_dragging = true
	_drag_offset = get_global_mouse_position() - position
	EventBus.chibi_clicked.emit()
	EventBus.chibi_drag_started.emit()

func _on_mouse_up(_event: InputEventMouseButton) -> void:
	if _is_dragging:
		_is_dragging = false
		EventBus.chibi_drag_ended.emit()
		# Keep chibi inside screen after drag
		position.x = clamp(position.x, EDGE_PADDING, screen_width - EDGE_PADDING)
		position.y = clamp(position.y, EDGE_PADDING, screen_height - EDGE_PADDING)

# ------------------------------------------------------------------
# Speech bubble
# ------------------------------------------------------------------
func speak(text: String) -> void:
	if _hide_tween and _hide_tween.is_valid():
		_hide_tween.kill()

	speech_label.text = text
	speech_bubble.modulate.a = 0.0
	speech_bubble.show()

	var in_tween := create_tween()
	in_tween.tween_property(speech_bubble, "modulate:a", 1.0, 0.25)

	await get_tree().create_timer(4.0).timeout

	if not is_instance_valid(self) or not speech_bubble.visible:
		return

	_hide_tween = create_tween()
	_hide_tween.tween_property(speech_bubble, "modulate:a", 0.0, 0.3)
	await _hide_tween.finished
	speech_bubble.hide()
