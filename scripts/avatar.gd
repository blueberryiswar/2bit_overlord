extends Node2D

var title : String = ""
var info : String = ""

func _ready() -> void:
	$HoverArea.mouse_entered.connect(func(): TooltipManager.show_info(title, info))
	$HoverArea.mouse_exited.connect(TooltipManager.hide_tooltip)

# in case it is removed while the mouse is on it
func _exit_tree() -> void:
	TooltipManager.hide_tooltip()

func set_sprite(frame : int) -> void:
	$Sprite2D.frame = frame
