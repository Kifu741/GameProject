extends Button




func _on_button_up() -> void:
	Global.level_number = 1
	get_tree().change_scene_to_file("res://Scenes/Levels/LVL 1.1/vyberpostavy1.1.tscn")
