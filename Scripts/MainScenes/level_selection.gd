extends Control
var previous_lvl = 3

func _ready() -> void:
	Global.in_LVL = false
	Engine.time_scale = 1.0
	if Global.is_level_completed(str(previous_lvl)) == false:
		$to_orcs.disabled = true
	else:
		$to_orcs.disabled = false

func _unhandled_input(event):
	if event.is_action_pressed("esc"):
			Global.in_upgrade = false
			Global.in_summon = false
			Global.in_item_selection = false
			get_tree().change_scene_to_file("res://Scenes/MainScenes/MainScene.tscn")
