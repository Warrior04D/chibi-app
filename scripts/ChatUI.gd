extends Control
# Chat panel. Hidden by default; toggled by double-clicking the chibi.

@onready var panel_container: PanelContainer = $PanelContainer
@onready var chat_messages: VBoxContainer = $PanelContainer/VBoxContainer/ScrollContainer/Messages
@onready var chat_input: LineEdit = $PanelContainer/VBoxContainer/LineEdit
@onready var scroll_container: ScrollContainer = $PanelContainer/VBoxContainer/ScrollContainer

func _ready() -> void:
	chat_input.text_submitted.connect(_on_text_submitted)
	panel_container.hide()

	EventBus.open_chat_requested.connect(_on_open_chat)
	EventBus.close_chat_requested.connect(_on_close_chat)
	EventBus.chibi_double_clicked.connect(toggle_chat)

func _on_open_chat() -> void:
	if not panel_container.visible:
		toggle_chat()

func _on_close_chat() -> void:
	if panel_container.visible:
		toggle_chat()

func toggle_chat() -> void:
	panel_container.visible = not panel_container.visible
	if panel_container.visible:
		chat_input.grab_focus()
		StateManager.mood = "chatting"
	else:
		# Returning control to the behaviour loop
		if StateManager.mood in ["chatting", "thinking"]:
			StateManager.mood = "calm"

func _on_text_submitted(text: String) -> void:
	if text.strip_edges() == "":
		return

	chat_input.text = ""
	add_message("You", text, Color(0.25, 0.6, 1.0))

	StateManager.mood = "thinking"
	var response: String = await ChatService.send_message(text)
	add_message("Chibi", response, Color(0.25, 0.85, 0.45))
	StateManager.mood = "chatting"

func add_message(sender: String, text: String, color: Color) -> void:
	var label := RichTextLabel.new()
	label.bbcode_enabled = true
	label.text = "[color=#%s]%s:[/color] %s" % [color.to_html(false), sender, text]
	label.fit_content = true
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	chat_messages.add_child(label)

	# Scroll to bottom once layout settles
	await get_tree().process_frame
	await get_tree().process_frame
	var scroll_bar := scroll_container.get_v_scroll_bar()
	scroll_container.scroll_vertical = int(scroll_bar.max_value)
