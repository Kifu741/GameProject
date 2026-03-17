extends Button



func _on_pressed() -> void:
	GameSaveGl.save_game()
	get_tree().change_scene_to_file("res://Scenes/MainScenes/main_menu.tscn")
	
