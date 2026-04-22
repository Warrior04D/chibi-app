extends Node
# Global signal bus so decoupled nodes (Chibi, ChatUI, etc.) can talk
# without needing direct references to each other.

signal chibi_clicked
signal chibi_double_clicked
signal chibi_drag_started
signal chibi_drag_ended
signal chibi_hovered
signal open_chat_requested
signal close_chat_requested
