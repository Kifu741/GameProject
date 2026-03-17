extends Control
func _ready() -> void:
	Global.in_LVL = false
	Engine.time_scale = 1.0

func _unhandled_input(event):
	if event.is_action_pressed("esc"):
		get_tree().change_scene_to_file("res://Scenes/MainScenes/level_selection.tscn")
