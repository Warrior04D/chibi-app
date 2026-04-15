extends Control

@onready var chat_messages = $PanelContainer/VBoxContainer/ScrollContainer/Messages
@onready var chat_input = $PanelContainer/VBoxContainer/LineEdit
@onready var panel_container = $PanelContainer

func _ready():
	chat_input.text_submitted.connect(_on_text_submitted)
	
	# Add spacing and styling dynamically if needed
	panel_container.hide() # Hidden by default, can be toggled by clicking Chibi
	
	# Connect to chibi click (Placeholder, would need signal from Chibi sprite area)
	# Eventbus.chibi_clicked.connect(toggle_chat)

func toggle_chat():
	panel_container.visible = !panel_container.visible
	if panel_container.visible:
		chat_input.grab_focus()

func _on_text_submitted(text: String):
	if text.strip_edges() == "":
		return
		
	chat_input.text = ""
	add_message("User", text, Color(0, 0.5, 1.0)) # Blue
	
	# Simulate Chibi typing / calling the AI service
	var response = await ChatService.send_message(text)
	add_message("Chibi", response, Color(0.2, 0.8, 0.2)) # Green

func add_message(sender: String, text: String, color: Color):
	var label = RichTextLabel.new()
	label.bbcode_enabled = true
	label.text = "[color=#%s]%s:[/color] %s" % [color.to_html(false), sender, text]
	label.fit_content = true
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	
	chat_messages.add_child(label)
	
	# Scroll to bottom after calling layout
	await get_tree().process_frame
	var scroll = $PanelContainer/VBoxContainer/ScrollContainer
	var max_scroll = scroll.get_v_scroll_bar().max_value
	scroll.scroll_vertical = max_scroll
