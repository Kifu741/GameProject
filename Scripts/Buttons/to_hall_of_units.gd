extends Button

func _on_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/MainScenes/hall_of_units.tscn")
