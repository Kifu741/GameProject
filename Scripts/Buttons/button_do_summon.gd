extends Button

func _on_pressed() -> void:
	Global.in_summon = true
	get_tree().change_scene_to_file("res://Scenes/MainScenes/Summon.tscn")
