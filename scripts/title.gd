extends Node2D

@export_file("*.tscn") var target_scene_path: String
var selection : = ""

func set_frame(frame : int) -> void:
	$Sprite2D.frame = frame


func _on_dragon_mouse_entered() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	set_frame(1)
	selection = "Dragon"

func _on_dragon_mouse_exited() -> void:
	if selection == "Dragon":
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		set_frame(0)
		selection = ""



func _on_lich_mouse_entered() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	set_frame(2)
	selection = "Lich"

func _on_lich_mouse_exited() -> void:
	if selection == "Lich":
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		set_frame(0)
		selection = ""

func game_start() -> void:
	if target_scene_path != "":
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		get_tree().change_scene_to_file.call_deferred(target_scene_path)
	
func _on_lich_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		game_start()


func _on_dragon_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		game_start()
