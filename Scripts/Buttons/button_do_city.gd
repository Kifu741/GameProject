extends Button



func _on_pressed() -> void:
	Global.in_upgrade = false
	Global.in_summon = false
	Global.in_item_selection = false
	get_tree().change_scene_to_file("res://Scenes/MainScenes/MainScene.tscn")
	GameSaveGl.save_game()
