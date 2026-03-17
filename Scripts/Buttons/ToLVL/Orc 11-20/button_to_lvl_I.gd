extends Button

var lvl_number: int = 11
var previous_lvl = 3
func  _ready() -> void:
	if Global.is_level_completed(str(previous_lvl)) == false:
		$"../LVL_I".disabled = true
	else:
		$"../LVL_I".disabled = false

func _on_button_up() -> void:
	Global.level_number = lvl_number
	get_tree().change_scene_to_file("res://Scenes/Levels/LVL 1.1/vyberpostavy1.1.tscn")
