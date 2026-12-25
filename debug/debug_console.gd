class_name DebugConsole
extends CanvasLayer

@onready var _log: RichTextLabel = $Log
@onready var _input_line: LineEdit = $Input

var _commands: Dictionary[String, Callable] = {}
var _descriptions: Dictionary[String, String] = {}
var _history: Array[String] = []
var _history_index: int = 0


func _ready() -> void:
	hide()
	_input_line.text_submitted.connect(_on_text_submitted)
	register("help", "Show all commands", _show_help)
	
	set_process_input(OS.is_debug_build())
	
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_console"):
		if visible:
			close()
		else:
			open()
	elif visible and event.is_action_pressed("ui_up"):
		_browse_history(-1)
	elif visible and event.is_action_pressed("ui_down"):
		_browse_history(1)
	else:
		return
		
	get_viewport().set_input_as_handled()
	
	
func register(command: String, description: String, handler: Callable) -> void:
	_commands[command] = handler
	_descriptions[command] = description
	
	
func open() -> void:
	get_tree().paused = true
	show()
	_input_line.clear()
	_input_line.edit()
	
	
func close() -> void:
	_input_line.release_focus()
	hide()
	get_tree().paused = false
	
	
func _on_text_submitted(text: String) -> void:
	var words: PackedStringArray = text.strip_edges().to_lower().split(" ", false)
	if words.is_empty():
		close()
		return
		
	_input_line.clear()
	_history.append(text)
	_history_index = _history.size()
	_print_line("> " + text)
	_run(words[0], words.slice(1))
	
	
func _run(command: String, args: PackedStringArray) -> void:
	if not _commands.has(command):
		_print_line("Unknown command, try 'help'")
		return
		
	var result: String = _commands[command].call(args)
	_print_line(result)
	

func _print_line(text: String) -> void:
	_log.add_text(text + "\n")
	
	
func _browse_history(step: int) -> void:
	if _history.is_empty():
		return
		
	_history_index = clampi(_history_index + step, 0, _history.size() - 1)
	_input_line.text = _history[_history_index]
	_input_line.caret_column = _input_line.text.length()
	
	
func _show_help(_args: PackedStringArray) -> String:
	var lines: PackedStringArray = []
	for command: String in _commands:
		lines.append("%s - %s" % [command, _descriptions[command]])
	return "\n".join(lines)
