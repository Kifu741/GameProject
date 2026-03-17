extends NinePatchRect

func _on_yes_button_up() -> void:
	Global.selected_characters = []
	for jmeno in Global.postavy.keys():
		if jmeno in Global.respawn_count.keys():
			Global.respawn_count[jmeno] -= int(Global.postavy[jmeno]/10)
			print("name: ",jmeno," Res.Count: ",Global.respawn_count[jmeno])
	get_tree().change_scene_to_file("res://Scenes/MainScenes/level_selection.tscn")
func _on_no_pressed() -> void:
	$".".visible = false
